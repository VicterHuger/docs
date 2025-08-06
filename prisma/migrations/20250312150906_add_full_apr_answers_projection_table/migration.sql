-- CreateTable
CREATE TABLE "fullAPRAnswersProjections" (
    "id" TEXT NOT NULL,
    "sections" JSONB NOT NULL,
    "service" JSONB NOT NULL,
    "regime" JSONB NOT NULL,
    "fullAPRForm" JSONB NOT NULL,
    "company" JSONB NOT NULL,
    "activityType" JSONB NOT NULL,
    "serviceNote" TEXT NOT NULL,
    "signatures" JSONB NOT NULL,
    "startDateIn" TIMESTAMP(3) NOT NULL,
    "endDateIn" TIMESTAMP(3) NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "fullAPRAnswersProjections_pkey" PRIMARY KEY ("id")
);
