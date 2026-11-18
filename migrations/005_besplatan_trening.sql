-- Neki klubovi (npr. pomladak) treniraju besplatno — bez obračuna klubu.
ALTER TABLE clubs ADD COLUMN free_training TINYINT NOT NULL DEFAULT 0;
