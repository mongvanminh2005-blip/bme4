-- Bộ ảnh thống nhất: quản trị viên chốt độ cuối (0–4) cho ảnh hoà phiếu.
-- Độ của ảnh = độ đã chốt → độ bác sĩ → độ đa số người phân loại (không tính "Cân nhắc").
-- Chạy sau trash.sql / perms.sql / dedup.sql.

alter table public.images add column if not exists final_grade smallint
  constraint images_final_grade_chk check (final_grade between 0 and 4);
alter table public.images add column if not exists final_by uuid references auth.users(id) on delete set null;
alter table public.images add column if not exists final_at timestamptz;

-- chỉ quản trị viên được xoá / chuyển lô / thay file, và chốt độ; người chốt + thời điểm do máy chủ ghi
create or replace function public.guard_image_update() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (new.deleted_at is distinct from old.deleted_at or new.batch_id <> old.batch_id
      or new.storage_path <> old.storage_path or new.user_id <> old.user_id)
     and not public.is_admin() then
    raise exception 'Chỉ quản trị viên được xoá, chuyển lô hoặc thay file ảnh';
  end if;
  if new.final_grade is distinct from old.final_grade or new.final_by is distinct from old.final_by
     or new.final_at is distinct from old.final_at then
    if not public.is_admin() then
      raise exception 'Chỉ quản trị viên được chốt độ cho ảnh';
    end if;
    if new.final_grade is null then
      new.final_by := null; new.final_at := null;
    else
      new.final_by := (select auth.uid()); new.final_at := now();
    end if;
  end if;
  return new;
end $$;
revoke all on function public.guard_image_update() from public, anon, authenticated;
