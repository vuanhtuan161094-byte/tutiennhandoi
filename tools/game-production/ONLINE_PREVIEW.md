# M01 online Web preview
The playable build runs over HTTPS and does not require Godot or ZIP extraction. This is a manual preview deployment, not release approval. GitHub Pages is public on this public repository; only deploy after confirming distribution rights for assets included in the candidate.
1. Repository Settings > Pages > Build and deployment > Source: GitHub Actions.
2. Actions > Publish M01 Web preview > Run workflow on main.
3. Supply a completed successful M01 Web CI run ID. The workflow validates source branch, workflow path and success, and downloads its exact SHA playable artifact. No rebuild.
4. After deploy succeeds, use the Pages environment URL. `build-info.txt` identifies the source SHA and run.
The intended URL is https://vuanhtuan161094-byte.github.io/tutiennhandoi/ (not guaranteed live until deployment succeeds).
Do not publish every intermediate build automatically. Browser QA and art acceptance remain separate. Save storage is per web origin.
