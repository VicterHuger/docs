-- AlterTable
ALTER TABLE "MediaProjection" ADD COLUMN     "status" TEXT,
ADD COLUMN     "videoDirectoryId" TEXT;

-- CreateTable
CREATE TABLE "videoDirectories" (
    "id" TEXT NOT NULL,
    "title" TEXT NOT NULL,
    "team" TEXT,
    "activityDate" TIMESTAMP(3) NOT NULL,
    "status" TEXT NOT NULL,
    "infractionCount" INTEGER NOT NULL DEFAULT 0,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "videoDirectories_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "videoDirectories_title_key" ON "videoDirectories"("title");

-- CreateIndex
CREATE UNIQUE INDEX "videoDirectories_team_activityDate_key" ON "videoDirectories"("team", "activityDate");

-- AddForeignKey
ALTER TABLE "MediaProjection" ADD CONSTRAINT "MediaProjection_videoDirectoryId_fkey" FOREIGN KEY ("videoDirectoryId") REFERENCES "videoDirectories"("id") ON DELETE CASCADE ON UPDATE CASCADE;
