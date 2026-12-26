-- "Ops update" notices: one per member when something new ships in the app.
-- payload: { title: short what's-new line, href: in-app path to open }.
alter table public.notifications drop constraint notifications_type_check;
alter table public.notifications add constraint notifications_type_check check (type in (
  'task_assigned', 'task_unassigned', 'task_submitted', 'task_approved',
  'changes_requested', 'task_reopened', 'task_cancelled',
  'deadline_approaching', 'task_overdue', 'day_closed', 'day_reopened',
  'help_requested', 'help_replied', 'help_solved', 'help_reopened', 'security_alert',
  'sign_in_refused', 'meeting_scheduled', 'meeting_cancelled', 'meeting_reminder',
  'task_reminder', 'review_waiting', 'lead_drafts_waiting', 'lead_reply_hot', 'meeting_booked',
  'join_requested', 'app_update'));
