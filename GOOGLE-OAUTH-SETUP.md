# Google OAuth setup state (2026-12-25)

- Google account logged in (user did takeover login)
- Google Cloud project: flash-park-509203-g2 ("My Project 23461")
- Account: adam4rell@gmail.com
- Existing credential: Desktop client 1 (1062641172512-h66...) — NOT usable for Android; need new Android + Web clients
- Android package: com.caliform.app
- Debug SHA-1 (from ~/.android/debug.keystore used to build delivered APK): E5:4D:E9:D9:C4:D9:E3:2C:3E:8F:D4:82:AD:18:F7:9B:0A:9D:84:EA
- Supabase project ref: sojlrharmvrthmrofxko (Caliform, eu-central-1)
- Supabase URL: https://sojlrharmvrthmrofxko.supabase.co
- Redirect URL to add in Supabase Auth: com.caliform.app://login-callback/
- App deep link already in AndroidManifest + signInWithOAuth(OAuthProvider.google, redirectTo: com.caliform.app://login-callback/)
- APK delivered: /home/ubuntu/Caliform.apk (debug, 187MB)
- Web preview: https://8734-iltrg04zemplo29bzrtxg-ec412cbb.sg1.manus.computer (port 8734, may need restart)

## Remaining steps
1. Google Cloud: configure OAuth consent screen (External, app name Caliform, support email adam4rell@gmail.com) if not configured
2. Create Android OAuth client: package com.caliform.app + SHA-1 above
3. Create Web OAuth client: record Client ID + Client Secret
4. Supabase dashboard (browser): Authentication > Providers > Google: enable, paste Web Client ID/Secret
5. Supabase dashboard: Authentication > URL Configuration > Redirect URLs: add com.caliform.app://login-callback/
6. Note: Supabase MCP has NO auth-provider config tool; Management API needs a personal access token — browser dashboard is the path
7. User tests Google button on phone with installed APK
- Android OAuth client CREATED: Caliform Android = 1062641172512-6pt20l6h2ip5idekkpvclirhfg0qsh79.apps.googleusercontent.com (package com.caliform.app, debug SHA-1)
- Web OAuth client CREATED: Caliform Web = 1062641172512-ahdjqrfe2glkvmq1nd6m4gbo147gkl76.apps.googleusercontent.com
- Web redirect URI set: https://sojlrharmvrthmrofxko.supabase.co/auth/v1/callback
- Web client secret: added via Add secret, copied to browser clipboard for Supabase paste (not stored in files)
- Consent screen branding FIXED: App name = Caliform (was ردك), support email adam4rell@gmail.com, authorized domain sojlrharmvrthmrofxko.supabase.co, developer contact adam4rell@gmail.com. Home/privacy/terms left empty (preview domain manus.computer rejected: Missing domain). Publishing status: Testing, Publish button disabled until branding complete — recheck after fix.
- flutter analyze: no issues. flutter test: passed. Web server port 8734: HTTP 200.
- Next: add adam4rell@gmail.com as Test user on Audience page; try Publish; then Supabase dashboard login (takeover) to enable Google provider + add redirect com.caliform.app://login-callback/
- Consent screen PUBLISHED: Publishing status = In production (External). Test user adam4rell@gmail.com added. Branding URLs on authorized domain sojlrharmvrthmrofxko.supabase.co (home /, privacy /privacy, terms /terms) saved and verified after reload.
- Remaining: Supabase dashboard login -> enable Google provider with Web Client ID/Secret -> add redirect com.caliform.app://login-callback/ -> test on phone APK.

## GitHub upload (2026-12-26)
- User request: upload all app files to GitHub, name it Caliform app/repo, fill all requirements, hide API key.
- Project: /home/ubuntu/caliform-flutter, NOT a git repo yet. Sizes: build/ 2.2G, .dart_tool 259M — must gitignore/exclude from GitHub.
- Secret handling: the Supabase publishable key was moved out of source code to `--dart-define` (`SUPABASE_URL` / `SUPABASE_PUBLISHABLE_KEY`). Only `dart-define.example.json` / `.env.example` placeholders are committed; real values stay in a gitignored local `dart-define.json`. No service-role key or OAuth client secret is stored in this repository.
- No GOCSPX secret, no service_role key found in source (excluding build artifacts). GOOGLE-OAUTH-SETUP.md contains client IDs only (not secrets) — client IDs are not secret but keep file careful.
- GitHub connector not enabled initially; raw gh blocked. Need manus-config connector ensure GitHub, then use "$MANUS_CONFIG_HOME/connectors/github/gh".
- Repo name requested: Caliform (user said "تطبيق caliform"). Create private repo by default per skill unless user wants public — ask? Skill says private by default. User wants marketing/hosted app, but code repo private is safer; can mention can make public later.
- Google side DONE: Android client 1062641172512-6pt20l6h2ip5idekkpvclirhfg0qsh79.apps.googleusercontent.com, Web client 1062641172512-ahdjqrfe2glkvmq1nd6m4gbo147gkl76.apps.googleusercontent.com, consent In production, name Caliform.
- Supabase side STILL PENDING user dashboard login (asked takeover 2026-12-25, no reply yet on that; new request is GitHub).
