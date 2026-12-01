# Zenohex API compatibility

This table maps [Zenohex](https://github.com/biyooon-ex/zenohex) APIs to their ZenohexPico counterparts. For brevity, the top-level module prefix is omitted from each cell: entries in the `Zenohex` column belong to the `Zenohex` module and entries in the `ZenohexPico` columns belong to the `ZenohexPico` module (for example, `Session.open/1` in the first column means `Zenohex.Session.open/1`). `---` indicates that the API is not supported yet, while `Not supportable` indicates that the API cannot be supported on that platform.

| Zenohex | ZenohexPico (Unix) | ZenohexPico (AtomVM) |
| --- | --- | --- |
| put/3 | put/3 | put/3 |
| delete/2 | --- | --- |
| get/3 | get/3 | get/3 |
| scout/3 | --- | --- |
| Config.default/0 | Config.default/0 | Config.default/0 |
| Config.from_env/0 | --- | --- |
| Config.from_file/1 | --- | --- |
| Config.from_json5/1 | --- | --- |
| Config.get_json/2 | Config.get/2 | Config.get/2 |
| Config.insert_json5/3 | Config.insert/3 | Config.insert/3 |
| Config.insert_json5_array_item/3 | --- | --- |
| Config.remove_json5_array_item/2 | --- | --- |
| ConfigMap.default/0 | --- | --- |
| ConfigMap.from_env/0 | --- | --- |
| ConfigMap.from_file/1 | --- | --- |
| ConfigMap.from_json5/1 | --- | --- |
| ConfigMap.get/2 | --- | --- |
| ConfigMap.insert/3 | --- | --- |
| ConfigMap.merge/2 | --- | --- |
| Session.open/0 | --- | --- |
| Session.open/1 | Session.open/1 | Session.open/1 |
| Session.close/1 | Session.close/1 | Session.close/1 |
| Session.closed?/1 | --- | --- |
| Session.put/4 | Session.put/4 | Session.put/4 |
| Session.delete/3 | --- | --- |
| Session.get/4 | Session.get/4 | Session.get/4 |
| Session.new_timestamp/1 | --- | --- |
| Session.info/1 | --- | --- |
| Session.declare_publisher/3 | --- | --- |
| Session.declare_subscriber/4 | Session.declare_subscriber/4 | Not supportable (AtomVM lacks `enif_send`) |
| Session.declare_querier/3 | --- | --- |
| Session.declare_queryable/4 | --- | --- |
| Publisher.put/3 | --- | --- |
| Publisher.delete/2 | --- | --- |
| Publisher.undeclare/1 | --- | --- |
| Subscriber.undeclare/1 | Subscriber.undeclare/1 | Not supportable |
| Querier.get/3 | --- | --- |
| Querier.get_async/3 | --- | --- |
| Querier.undeclare/1 | --- | --- |
| Queryable.undeclare/1 | --- | --- |
| Query.reply/4 | --- | --- |
| Query.reply_error/3 | --- | --- |
| Query.reply_delete/3 | --- | --- |
| Liveliness.get/4 | --- | --- |
| Liveliness.declare_subscriber/3 | --- | --- |
| Liveliness.undeclare_subscriber/1 | --- | --- |
| Liveliness.declare_token/2 | --- | --- |
| Liveliness.undeclare_token/1 | --- | --- |
| Matching.status/1 | --- | --- |
| Matching.declare_listener/2 | --- | --- |
| Matching.undeclare_listener/1 | --- | --- |
| Scouting.scout/3 | --- | --- |
| Scouting.declare_scout/3 | --- | --- |
| Scouting.stop_scout/1 | --- | --- |
| KeyExpr.canonize/1 | --- | --- |
| KeyExpr.join/2 | --- | --- |
| KeyExpr.valid?/1 | --- | --- |
| KeyExpr.intersects?/2 | --- | --- |
| KeyExpr.includes?/2 | --- | --- |

## Notable API differences

- `Zenohex.Config.default/0` returns a JSON binary directly, whereas `ZenohexPico.Config.default/0` returns `{:ok, reference()}` on success (or `{:error, term()}`).
- `ZenohexPico.Config.get/2` and `ZenohexPico.Config.insert/3` accept only supported atom keys. See the `ZenohexPico.Config` documentation for the list of supported keys. In contrast, `Zenohex.Config.get_json/2` and `Zenohex.Config.insert_json5/3` use string key paths.
