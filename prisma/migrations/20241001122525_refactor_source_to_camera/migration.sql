/*
  Warnings:

  - You are about to drop the column `sourceId` on the `Team` table. All the data in the column will be lost.
  - You are about to drop the `Source` table. If the table is not empty, all the data it contains will be lost.

*/
-- DropForeignKey
ALTER TABLE "Team" DROP CONSTRAINT "Team_sourceId_fkey";

-- AlterTable
ALTER TABLE "Team" DROP COLUMN "sourceId";

-- DropTable
DROP TABLE "Source";

-- DropEnum
DROP TYPE "SourceType";

-- CreateTable
CREATE TABLE "cameras" (
    "id" TEXT NOT NULL,
    "serieNumber" TEXT,
    "warrantyValidityDate" TIMESTAMP(3),
    "observation" TEXT,
    "cameraModelId" TEXT,
    "cameraStatusId" TEXT,
    "teamId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "cameras_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "cameras_teamId_key" ON "cameras"("teamId");

-- AddForeignKey
ALTER TABLE "cameras" ADD CONSTRAINT "cameras_teamId_fkey" FOREIGN KEY ("teamId") REFERENCES "Team"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cameras" ADD CONSTRAINT "cameras_cameraModelId_fkey" FOREIGN KEY ("cameraModelId") REFERENCES "camerasModel"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "cameras" ADD CONSTRAINT "cameras_cameraStatusId_fkey" FOREIGN KEY ("cameraStatusId") REFERENCES "camerasStatus"("id") ON DELETE SET NULL ON UPDATE CASCADE;
