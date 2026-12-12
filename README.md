# NameOcean Homebrew tap

```bash
brew install nameocean/tap/nameocean   # NameOcean CLI
brew trust --formula nameocean/tap/nameokv   # Homebrew 7 asks once per formula
brew install nameocean/tap/nameokv     # NameoKV, Redis-protocol key-value server
brew services start nameocean/tap/nameokv
```

Formulae here are written by the release processes; don't edit them by hand.

- `nameocean`: GoReleaser in the CLI's release. Docs: <https://nameocean.net/developers/cli/>
- `nameokv`: `fab homebrew` in [NameOcean/nameokv](https://github.com/NameOcean/nameokv), from `packaging/homebrew/nameokv.rb.in`. Docs: <https://nameocean.net/nameokv/>
