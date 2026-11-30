# Hex-Smoke
Standalone FiveM resource (requires standard OneSync for server ped coordinates and routing buckets).
Place Hex-Smoke in resources and add `ensure Hex-Smoke` to server.cfg. Use /smoke.
Defaults: 9 seconds, nominal 25m diameter, 9 native particle emitters, 100m render distance, 8 clouds per routing bucket. No damage or actual gas weapon. 120-second server-enforced cooldown from successful cast, per connected player. Early attempts show remaining seconds in standard FiveM chat. Cooldown resets on disconnect or resource restart. Optional ACE: set RequireAce=true and grant `add_ace group.admin hex.smoke allow` (or your chosen group).
Native effects have no exact physical diameter guarantee; tune Radius and Scale in config.lua in game. Smoke may linger briefly after stopping. Nearby clients refresh every 1.5 seconds. No framework dependency or custom assets. Not tested in a live FiveM instance.
