import { MigrationInterface, QueryRunner } from 'typeorm';

export class HotelImageGallery1731000000014 implements MigrationInterface {
  name = 'HotelImageGallery1731000000014';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      ALTER TABLE hotels
        ADD COLUMN IF NOT EXISTS "imageUrls" jsonb NOT NULL DEFAULT '[]'::jsonb
    `);
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`
      ALTER TABLE hotels
        DROP COLUMN IF EXISTS "imageUrls"
    `);
  }
}
