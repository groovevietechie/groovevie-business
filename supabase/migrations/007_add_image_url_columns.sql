-- Add image_url columns to menus and menu_categories tables
-- Migration: 007_add_image_url_columns.sql

-- Add image_url column to menus table
ALTER TABLE menus
ADD COLUMN image_url TEXT;

-- Add image_url column to menu_categories table
ALTER TABLE menu_categories
ADD COLUMN image_url TEXT;