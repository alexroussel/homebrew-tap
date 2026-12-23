# alexroussel/tap

A [Homebrew](https://brew.sh) tap for my macOS apps.

| App | What it is | Install |
| --- | --- | --- |
| [Arbor](https://github.com/alexroussel/Arbor) | Visual Git client | `brew install --cask arbor` |
| [Momentum](https://github.com/alexroussel/Momentum) | Local-first focus timer | `brew install --cask momentum` |

## Set up

Once, before the first install:

```sh
brew tap alexroussel/tap
brew trust alexroussel/tap # Homebrew 7 and later
```

The apps are universal (Apple silicon and Intel) and not notarized by Apple yet, so macOS blocks their
first launch. Open the app once, then click _Open Anyway_ in _System Settings → Privacy & Security_.

The apps update themselves, so `brew upgrade` skips them; `brew upgrade --greedy` includes them.

If you installed Arbor or Momentum from its own repository before, run the two commands above, then
`brew untap alexroussel/arbor` or `brew untap alexroussel/momentum`. The app and its data stay in place.

## Remove

```sh
brew uninstall --cask momentum       # keeps your data
brew uninstall --cask --zap momentum # deletes it too
```

## Maintenance

- **New releases** are picked up every four hours by the [Update](.github/workflows/update.yml) workflow,
  which sets the version and SHA-256 of each cask. For one right away: `gh workflow run update.yml`.
- **Every change** is installed, launched and uninstalled on a Mac by the
  [Test](.github/workflows/test.yml) workflow.
- **To add an app**, copy a file in [`Casks/`](Casks), change it, and add a line to the table above. The
  app needs a `.dmg` in its GitHub releases, with tags such as `v1.2.3`. The workflows find it by themselves.
- GitHub pauses scheduled workflows after 60 days without a commit here. It sends an email first; the
  Actions tab turns them back on.
