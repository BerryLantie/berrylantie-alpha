# Migration Tests

Fixture harus mencakup:

- setiap schema version lama;
- interrupted migration;
- unknown field;
- corrupt record;
- legacy Minetest IDs;
- schematic orientation;
- missing asset dependency;
- rollback dari backup.

Migration report dibandingkan snapshot expected.
