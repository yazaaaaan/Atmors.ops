-- Team owners can make people admins again in the Atmors workspace.
--
-- 20261212000100 made the owners the only admins there: invites were forced to
-- 'member' and nobody could be promoted. Owners now pick any role, as in every
-- other company. Unchanged: join requests still come in as members, only the
-- owners (owner + co-owners) add or remove people, and an owner can't be
-- demoted or switched off.
-- Tags: FR-002 SEC-AUTHZ

create or replace function public.invite_member(p_organization_id uuid, p_email text, p_role public.member_role default 'member')
returns public.invitations
language plpgsql security definer set search_path = '' as $$
declare i public.invitations; v_email text := lower(btrim(coalesce(p_email, '')));
begin
  perform app.require_team_manager(p_organization_id);
  if v_email !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' or char_length(v_email) > 320 then
    perform app.fail('OT422', 'a valid email is required');
  end if;
  if exists (select 1 from public.memberships m join public.profiles p on p.user_id = m.user_id
             where m.organization_id = p_organization_id and p.email = v_email and m.status = 'active') then
    perform app.fail('OT409', 'this person is already on the team');
  end if;
  update public.invitations set revoked_at = now()
   where organization_id = p_organization_id and email = v_email and accepted_at is null and revoked_at is null;
  insert into public.invitations (organization_id, email, role, invited_by)
  values (p_organization_id, v_email, coalesce(p_role, 'member'), auth.uid()) returning * into i;
  perform app.audit(p_organization_id, 'member.invited', 'invitation', i.id, jsonb_build_object('email', v_email, 'role', i.role));
  return i;
end $$;

create or replace function public.set_member_role(p_organization_id uuid, p_user_id uuid, p_role public.member_role)
returns public.memberships
language plpgsql security definer set search_path = '' as $$
declare m public.memberships; v_old public.member_role;
begin
  perform app.require_team_manager(p_organization_id);
  select * into m from public.memberships where organization_id = p_organization_id and user_id = p_user_id for update;
  if not found then perform app.fail('OT404', 'member not found'); end if;
  if p_role is null then perform app.fail('OT422', 'role is required'); end if;
  if m.role = p_role then return m; end if;
  if app.is_team_owner(p_organization_id, p_user_id) then
    perform app.fail('OT409', 'a team owner stays an admin');
  end if;
  if m.role = 'admin' then perform app.assert_not_last_admin(p_organization_id, p_user_id); end if;
  v_old := m.role;
  update public.memberships set role = p_role where id = m.id returning * into m;
  perform app.audit(p_organization_id, 'member.role_changed', 'membership', m.id,
    jsonb_build_object('user_id', p_user_id, 'from', v_old, 'to', p_role));
  return m;
end $$;
