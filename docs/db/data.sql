INSERT INTO categories (name) VALUES
('野菜'),
('肉'),
('魚'),
('乳製品'),
('卵'),
('飲料'),
('調味料'),
('冷凍食品'),
('その他')
ON CONFLICT (name) DO NOTHING;

INSERT INTO storage_locations (name) VALUES
('冷蔵庫'),
('冷凍庫'),
('野菜室'),
('常温'),
('その他')
ON CONFLICT (name) DO NOTHING;