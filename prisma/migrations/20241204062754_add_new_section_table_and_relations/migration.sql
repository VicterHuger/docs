/*
  Warnings:

  - You are about to drop the column `name` on the `fullAPRSections` table. All the data in the column will be lost.
  - Added the required column `sectionTypeId` to the `fullAPRSections` table without a default value. This is not possible if the table is not empty.

*/
-- DropIndex
DROP INDEX "fullAPRSections_name_key";

-- AlterTable
ALTER TABLE "fullAPRSections" DROP COLUMN "name",
ADD COLUMN     "code" TEXT,
ADD COLUMN     "description" TEXT,
ADD COLUMN     "images" TEXT[],
ADD COLUMN     "mandatory" BOOLEAN NOT NULL DEFAULT false,
ADD COLUMN     "sectionTypeId" TEXT NOT NULL;

-- CreateTable
CREATE TABLE "fullAPRSectionTypes" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fullAPRSectionTypes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "fullAPRFormSectionQuestions" (
    "id" TEXT NOT NULL,
    "aprId" TEXT NOT NULL,
    "sectionId" TEXT NOT NULL,
    "questionId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,
    "orderQuestion" INTEGER NOT NULL,
    "orderSection" INTEGER NOT NULL,

    CONSTRAINT "fullAPRFormSectionQuestions_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "fullAPRSectionTypes_name_key" ON "fullAPRSectionTypes"("name");

-- AddForeignKey
ALTER TABLE "fullAPRSections" ADD CONSTRAINT "fullAPRSections_sectionTypeId_fkey" FOREIGN KEY ("sectionTypeId") REFERENCES "fullAPRSectionTypes"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fullAPRFormSectionQuestions" ADD CONSTRAINT "fullAPRFormSectionQuestions_aprId_fkey" FOREIGN KEY ("aprId") REFERENCES "fullAPRs"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fullAPRFormSectionQuestions" ADD CONSTRAINT "fullAPRFormSectionQuestions_sectionId_fkey" FOREIGN KEY ("sectionId") REFERENCES "fullAPRSections"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "fullAPRFormSectionQuestions" ADD CONSTRAINT "fullAPRFormSectionQuestions_questionId_fkey" FOREIGN KEY ("questionId") REFERENCES "fullAPRQuestions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
