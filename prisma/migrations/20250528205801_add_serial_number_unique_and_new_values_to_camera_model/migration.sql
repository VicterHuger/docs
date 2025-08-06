/*
  Warnings:

  - A unique constraint covering the columns `[serieNumber]` on the table `cameras` will be added. If there are existing duplicate values, this will fail.

*/
-- DropIndex
DROP INDEX "cameras_teamId_key";

-- AlterTable
ALTER TABLE "cameras" ADD COLUMN     "implementedYear" TEXT,
ADD COLUMN     "movementDate" TIMESTAMP(3),
ADD COLUMN     "softwareInstalled" TEXT,
ADD COLUMN     "totemId" TEXT;

-- CreateIndex
CREATE UNIQUE INDEX "cameras_serieNumber_key" ON "cameras"("serieNumber");
