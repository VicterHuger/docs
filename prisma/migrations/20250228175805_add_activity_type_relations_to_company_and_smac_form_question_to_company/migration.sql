/*
  Warnings:

  - A unique constraint covering the columns `[smacFormQuestionId,activityTypeId,companyId]` on the table `activityTypesOnSmacFormQuestions` will be added. If there are existing duplicate values, this will fail.

*/
-- DropIndex
DROP INDEX "activityTypesOnSmacFormQuestions_smacFormQuestionId_activit_key";

-- AlterTable
ALTER TABLE "activityTypesOnSmacFormQuestions" ADD COLUMN     "companyId" TEXT;

-- CreateTable
CREATE TABLE "activityTypesOnCompanies" (
    "id" TEXT NOT NULL,
    "companyId" TEXT NOT NULL,
    "activityTypeId" TEXT NOT NULL,

    CONSTRAINT "activityTypesOnCompanies_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "activityTypesOnCompanies_activityTypeId_companyId_key" ON "activityTypesOnCompanies"("activityTypeId", "companyId");

-- CreateIndex
CREATE UNIQUE INDEX "activityTypesOnSmacFormQuestions_smacFormQuestionId_activit_key" ON "activityTypesOnSmacFormQuestions"("smacFormQuestionId", "activityTypeId", "companyId");

-- AddForeignKey
ALTER TABLE "activityTypesOnSmacFormQuestions" ADD CONSTRAINT "activityTypesOnSmacFormQuestions_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "companies"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activityTypesOnCompanies" ADD CONSTRAINT "activityTypesOnCompanies_companyId_fkey" FOREIGN KEY ("companyId") REFERENCES "companies"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "activityTypesOnCompanies" ADD CONSTRAINT "activityTypesOnCompanies_activityTypeId_fkey" FOREIGN KEY ("activityTypeId") REFERENCES "ActivityType"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
