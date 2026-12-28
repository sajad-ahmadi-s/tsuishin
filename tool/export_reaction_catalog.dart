import 'dart:io';

import 'package:emojis/emoji.dart';

void main() {
  final values = Emoji.all().map((emoji) => emoji.char).toSet().toList()
    ..sort();
  final prior = File('supabase/migrations/20261217050000_message_deletion.sql')
      .readAsStringSync();
  final start = prior.indexOf(
    'create or replace function public.set_direct_reaction',
  );
  final function = prior
      .substring(start, prior.lastIndexOf('commit;'))
      .replaceFirst(
        "reaction_emoji not in ('👍','❤️','😂','😮','😢','🙏')",
        'not exists (select 1 from public.reaction_emojis allowed where allowed.emoji = reaction_emoji)',
      );
  final sql = StringBuffer('''-- Catalog generated from emojis 3.3.0. Regenerate with tool/export_reaction_catalog.dart.
begin;
create table public.reaction_emojis (emoji text primary key);
revoke all on public.reaction_emojis from public,anon,authenticated;
alter table public.reaction_emojis enable row level security;
insert into public.reaction_emojis(emoji) values
''');
  sql.writeln(
    '${values.map((emoji) => "('${emoji.replaceAll("'", "''")}')").join(',\n')};',
  );
  sql.writeln('''alter table public.message_reactions drop constraint message_reactions_emoji_check;
alter table public.message_reactions add constraint message_reactions_emoji_fkey
  foreign key(emoji) references public.reaction_emojis(emoji);
''');
  sql.writeln(function);
  sql.writeln('commit;');
  File('supabase/migrations/20261217070000_full_reactions.sql')
      .writeAsStringSync(sql.toString());
  stdout.writeln('Exported ${values.length} reaction emoji sequences.');
}
