/*
  Warnings:

  - A unique constraint covering the columns `[hash]` on the table `MediaProjection` will be added. If there are existing duplicate values, this will fail.
  - A unique constraint covering the columns `[fileName]` on the table `MediaProjection` will be added. If there are existing duplicate values, this will fail.
  - A unique constraint covering the columns `[filePath]` on the table `MediaProjection` will be added. If there are existing duplicate values, this will fail.

*/
-- AlterTable
ALTER TABLE "MediaProjection" ADD COLUMN     "activityDate" TIMESTAMP(3),
ADD COLUMN     "fileName" TEXT,
ADD COLUMN     "filePath" TEXT,
ADD COLUMN     "hash" TEXT,
ADD COLUMN     "team" JSONB,
ALTER COLUMN "serviceId" DROP NOT NULL;

-- CreateIndex
CREATE UNIQUE INDEX "MediaProjection_hash_key" ON "MediaProjection"("hash");

-- CreateIndex
CREATE UNIQUE INDEX "MediaProjection_fileName_key" ON "MediaProjection"("fileName");

-- CreateIndex
CREATE UNIQUE INDEX "MediaProjection_filePath_key" ON "MediaProjection"("filePath");
