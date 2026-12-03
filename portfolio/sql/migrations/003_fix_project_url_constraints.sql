-- 003_fix_project_url_constraints.sql
-- Run this on an EXISTING database so the two URL checks match the application
-- (ImageUrlRules.Pattern and ProjectForm.VideoUrl). Safe to re-run.
-- A new database created from schema.sql already has these constraints and does not need it.

BEGIN;

ALTER TABLE portfolio.project DROP CONSTRAINT IF EXISTS ck_project_video_url;
ALTER TABLE portfolio.project
    ADD CONSTRAINT ck_project_video_url CHECK (video_url IS NULL OR video_url ~
        '^https?://(www[.])?(youtube[.]com/(watch[?]v=|shorts/)|youtu[.]be/)[A-Za-z0-9_-]{11}([&?#/].*)?$');

ALTER TABLE portfolio.project_image DROP CONSTRAINT IF EXISTS ck_image_url;
ALTER TABLE portfolio.project_image
    ADD CONSTRAINT ck_image_url CHECK (
        image_url ~* '^(/uploads/projects/[a-f0-9]{32}[.](jpe?g|png|gif|webp)|https?://[^[:space:]]+[.](jpe?g|png|gif|webp|svg)([?][^[:space:]]*)?)$'
    );

COMMIT;
