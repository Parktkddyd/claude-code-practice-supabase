revoke all on function public._handle_new_user() from public;
revoke all on function public._set_updated_at() from public;
revoke execute on function public._handle_new_user() from anon;
revoke execute on function public._handle_new_user() from authenticated;
revoke execute on function public._set_updated_at() from anon;
revoke execute on function public._set_updated_at() from authenticated;
