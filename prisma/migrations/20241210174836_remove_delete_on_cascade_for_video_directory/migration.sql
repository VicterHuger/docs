-- DropForeignKey
ALTER TABLE "MediaProjection" DROP CONSTRAINT "MediaProjection_videoDirectoryId_fkey";

-- AddForeignKey
ALTER TABLE "MediaProjection" ADD CONSTRAINT "MediaProjection_videoDirectoryId_fkey" FOREIGN KEY ("videoDirectoryId") REFERENCES "videoDirectories"("id") ON DELETE SET NULL ON UPDATE CASCADE;
