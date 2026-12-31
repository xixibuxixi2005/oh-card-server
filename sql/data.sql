-- OH 卡潜意识探索系统 · 最小种子数据
-- 用法：mysql -u root -p ohcard_explore < sql/data.sql
-- 说明：一期最小集，用于联调与答辩演示；重复执行会产生重复行，重置请先清空对应表

-- 议题
INSERT INTO t_topic(name, description, category, sort_order)
VALUES ('自我认知', '探索我如何看待自己', 'SELF', 1);

-- 字卡（图卡后续按 img_001.jpg 形式补 image_url）
INSERT INTO t_card(type, text_content, tags, guide_text, sort_order)
VALUES ('TEXT', '边界', '关系,自我', '看到这个词，你想到什么？', 1);

-- 敏感词 / 危机词
INSERT INTO t_sensitive_word(word, level, action, enabled)
VALUES ('不想活', 'HIGH', 'BLOCK_SHARE_AND_SHOW_HELP', 1);
