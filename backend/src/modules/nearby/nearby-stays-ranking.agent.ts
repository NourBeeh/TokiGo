import { Inject, Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { AI_PROVIDER, AiProvider } from '../ai/ai.provider';
import { PromotionalStay } from './promotional-stay.model';
import { AgentRegistry } from '../agents/agent-registry.service';
import { TokiAgent } from '../agents/agent-contract';
import { matchCity } from '../../common/market/city-coordinates';

const MAX_AI_CANDIDATES = 40;
const AI_TIMEOUT_MS = 3_500;
const MAX_RESULTS = 8;

/**
 * Agent 1: ranks only hotels already confirmed by the provider.
 *
 * It cannot invent a hotel or price. A failed, slow, or malformed AI answer
 * falls back to the deterministic ranking supplied by the caller.
 */
@Injectable()
export class NearbyStaysRankingAgent implements TokiAgent, OnModuleInit {
  readonly agentId = 'nearby-stays-ranking';
  readonly responsibility =
    'Select up to eight provider-priced stays: cities must be ordered nearest to farthest, then choose the best low-price, high-rating offer within each city.';
  private readonly logger = new Logger(NearbyStaysRankingAgent.name);

  constructor(
    @Inject(AI_PROVIDER) private readonly ai: AiProvider | null,
    private readonly registry: AgentRegistry,
  ) {}

  onModuleInit(): void {
    this.registry.register(this);
  }

  async select(
    candidates: PromotionalStay[],
    deterministicOrder: PromotionalStay[],
    limit = MAX_RESULTS,
  ): Promise<PromotionalStay[]> {
    const count = Math.min(Math.max(1, limit), MAX_RESULTS);
    const bounded = candidates.slice(0, MAX_AI_CANDIDATES);
    const known = new Map(bounded.map((stay) => [stay.hotelId, stay]));
    const fallback = selectByCityPolicy(deterministicOrder, [], count);
    if (!this.ai || known.size <= count) return fallback;

    const prompt = [
      'You are TokiGo Agent 1, the nearby hotel selector.',
      `Choose and order up to ${count} hotels from the supplied candidates.`,
      'Return one hotel per city. City order is strict: nearest city first, farthest last.',
      'Within each city, prefer the lower-priced hotel with the higher rating and stronger review evidence.',
      'Ratings without reviews are weaker evidence than ratings with many reviews.',
      'Every candidate has already returned a provider price. Do not invent IDs, prices, availability, or other facts.',
      'Return only JSON in this shape: {"hotelIds":["existing-id", ...]}.',
      `Candidates: ${JSON.stringify(
        bounded.map((stay) => ({
          id: stay.hotelId,
          city: stay.city,
          distanceKm: stay.distanceKm,
          price: stay.promotionalMinimumPrice,
          currency: stay.currency,
          rating: stay.rating,
          reviews: stay.reviewCount,
        })),
      )}`,
    ].join('\n');

    try {
      const response = await withTimeout(
        this.ai.generate(prompt, undefined, 400),
        AI_TIMEOUT_MS,
      );
      const ids = parseHotelIds(response.text ?? '');
      const uniqueKnown = [...new Set(ids)].filter((id) => known.has(id));
      if (uniqueKnown.length === 0) return fallback;
      return selectByCityPolicy(
        deterministicOrder,
        uniqueKnown.map((id) => known.get(id)!),
        count,
      );
    } catch (error) {
      this.logger.warn(`AI ranking unavailable; using deterministic order: ${(error as Error).message}`);
      return fallback;
    }
  }

}

/**
 * Makes city proximity the primary order. AI can choose among hotels in a
 * city, but it cannot move a farther city ahead of a nearer one. When AI is
 * unavailable, each city's deterministic winner balances price and rating.
 */
function selectByCityPolicy(
  deterministicOrder: PromotionalStay[],
  aiPreferenceOrder: PromotionalStay[],
  count: number,
): PromotionalStay[] {
  const byCity = new Map<string, PromotionalStay[]>();
  for (const stay of deterministicOrder) {
    const key = cityKey(stay);
    const group = byCity.get(key) ?? [];
    group.push(stay);
    byCity.set(key, group);
  }
  const aiPosition = new Map(
    aiPreferenceOrder.map((stay, index) => [stay.hotelId, index]),
  );

  return [...byCity.entries()]
    .map(([key, stays]) => {
      const rankedWithinCity = rankCityOffers(stays);
      const best = rankedWithinCity[0];
      const preferredAi = stays
        .filter((stay) => aiPosition.has(stay.hotelId))
        .sort((a, b) => aiPosition.get(a.hotelId)! - aiPosition.get(b.hotelId)!)[0];
      const winner = preferredAi &&
          qualityScore(preferredAi, stays) >= qualityScore(best, stays) - 0.02
        ? preferredAi
        : best;
      return {
        key,
        winner,
        nearestDistanceKm: Math.min(...stays.map((stay) => stay.distanceKm)),
      };
    })
    .sort((a, b) =>
      a.nearestDistanceKm - b.nearestDistanceKm || a.key.localeCompare(b.key),
    )
    .slice(0, count)
    .map((entry) => entry.winner);
}

function cityKey(stay: PromotionalStay): string {
  const canonical = matchCity(stay.city, stay.country);
  return canonical?.id ?? `${stay.country.toUpperCase()}:${stay.city.trim().toLowerCase()}`;
}

/** Same-city offer quality: equal weight to normalized price and rating. */
function rankCityOffers(stays: PromotionalStay[]): PromotionalStay[] {
  return [...stays].sort((a, b) =>
    qualityScore(b, stays) - qualityScore(a, stays) ||
    (b.reviewCount ?? 0) - (a.reviewCount ?? 0) ||
    a.promotionalMinimumPrice - b.promotionalMinimumPrice ||
    a.hotelId.localeCompare(b.hotelId),
  );
}

function qualityScore(stay: PromotionalStay, group: PromotionalStay[]): number {
  const minPrice = Math.min(...group.map((candidate) => candidate.promotionalMinimumPrice));
  const maxPrice = Math.max(...group.map((candidate) => candidate.promotionalMinimumPrice));
  const priceSpan = maxPrice - minPrice;
  const priceScore = priceSpan > 0
    ? 1 - (stay.promotionalMinimumPrice - minPrice) / priceSpan
    : 1;
  const ratingScore = stay.rating === null
    ? 0
    : Math.max(0, Math.min(5, stay.rating)) / 5;
  return priceScore * 0.5 + ratingScore * 0.5;
}

function parseHotelIds(text: string): string[] {
  const start = text.indexOf('{');
  const end = text.lastIndexOf('}');
  if (start < 0 || end <= start) return [];
  try {
    const parsed = JSON.parse(text.slice(start, end + 1));
    return Array.isArray(parsed?.hotelIds)
      ? parsed.hotelIds.filter((id: unknown): id is string => typeof id === 'string')
      : [];
  } catch {
    return [];
  }
}

function withTimeout<T>(promise: Promise<T>, timeoutMs: number): Promise<T> {
  let timer: NodeJS.Timeout | undefined;
  const timeout = new Promise<T>((_, reject) => {
    timer = setTimeout(() => reject(new Error('AI ranking timeout')), timeoutMs);
    timer.unref?.();
  });
  return Promise.race([promise, timeout]).finally(() => {
    if (timer) clearTimeout(timer);
  });
}
