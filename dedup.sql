-- Phát hiện ảnh trùng khi tải lên
-- file_hash: mã SHA-256 của file gốc (tính trong trình duyệt trước khi nén/cắt), để nhận ra ảnh trùng nội dung kể cả khi đổi tên
-- orig_size: dung lượng file gốc (byte)
-- Ảnh tải lên trước bản này không có mã: web so theo tên tệp (bỏ phần đuôi) cho các ảnh đó.
alter table public.images add column if not exists file_hash text;
alter table public.images add column if not exists orig_size bigint;
create index if not exists images_file_hash_idx on public.images(file_hash) where file_hash is not null;
