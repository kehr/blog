# Blog

Powered by Jekyll with [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) theme.

## Local Development

Requires Ruby 3.1+ with Bundler 2+; on a fresh macOS machine two commands
set everything up:

```bash
make bootstrap   # one-time per machine: Homebrew, mise, the Ruby pinned in .ruby-version
make install     # gems into vendor/bundle, isolated from the global gem home
make serve       # dev server with livereload
```

Visit http://127.0.0.1:4000/

### Ruby environment

`.ruby-version` pins the interpreter and [mise](https://mise.jdx.dev) picks
it up per directory. `make bootstrap` installs Homebrew (if missing), mise
and that Ruby, and applies the mise settings this repo needs: idiomatic
version files enabled (so mise reads `.ruby-version`), a hard error instead
of a silent PATH fallback, and Ruby artifact attestation verification off
(the sigstore trust root is unreachable from some networks). The make
targets call the mise shims directly when they exist, so no shell config
change is required; adding `~/.local/share/mise/shims` to your PATH makes
plain `ruby`/`bundle` behave the same way.

`make test` runs the script tests and needs the Python dev requirements:

```bash
python3 -m pip install -r scripts/requirements-dev.txt
```
