-- CreateTable
CREATE TABLE "FullAPRAnsweredEvent" (
    "id" TEXT NOT NULL,
    "streamId" TEXT NOT NULL,
    "type" TEXT NOT NULL,
    "payload" JSONB NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "version" INTEGER NOT NULL,
    "actor" TEXT,

    CONSTRAINT "FullAPRAnsweredEvent_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "FullAPRAnsweredEvent_streamId_idx" ON "FullAPRAnsweredEvent"("streamId");

-- CreateIndex
CREATE UNIQUE INDEX "FullAPRAnsweredEvent_version_streamId_key" ON "FullAPRAnsweredEvent"("version", "streamId");
