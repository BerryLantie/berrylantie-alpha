# Coding Style

- Lua modules mengembalikan table jika masuk akal.
- Validate input di public boundary.
- No hidden global state.
- Use early returns for errors.
- Separate pure calculation from engine side effects.
- Include type-like comments for complex tables.
- Log with correlation ID.
- Never trust client-provided owner, price, quality, timestamp, or permission.
- Keep globalstep work bounded.
