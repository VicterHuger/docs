-- AlterTable
ALTER TABLE "MediaProjection" ADD COLUMN     "autoDelete" BOOLEAN;

-- CreateTable
CREATE TABLE "videoRetentionPolicies" (
    "id" TEXT NOT NULL,
    "retentionDays" INTEGER NOT NULL,
    "userId" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "videoRetentionPolicies_pkey" PRIMARY KEY ("id")
);

-- AddForeignKey
ALTER TABLE "videoRetentionPolicies" ADD CONSTRAINT "videoRetentionPolicies_userId_fkey" FOREIGN KEY ("userId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
