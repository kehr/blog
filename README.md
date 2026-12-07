# Blog

Powered by Jekyll with [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) theme.

## Local Development

Requires Ruby 3.1+ with Bundler 2+. `make check-toolchain` reports what is
missing; the Ruby bundled with macOS is too old for both.

```bash
make install   # install gems into vendor/bundle, isolated from the global gem home
make serve     # dev server with livereload
```

Visit http://127.0.0.1:4000/

### Ruby environment

`.ruby-version` pins the interpreter. A version manager such as
[mise](https://mise.jdx.dev) or rbenv picks it up automatically when you
enter this directory:

```bash
brew install mise
mise install ruby@3.4.12        # once per machine
mise use --global ruby@3.4.12   # default for directories without .ruby-version
```

Enable idiomatic version files so mise reads `.ruby-version`:

```bash
mise settings set idiomatic_version_file_enable_tools ruby
```

`make test` runs the script tests and needs the Python dev requirements:

```bash
python3 -m pip install -r scripts/requirements-dev.txt
```
