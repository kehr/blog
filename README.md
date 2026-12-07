# Blog

Powered by Jekyll with [Chirpy](https://github.com/cotes2020/jekyll-theme-chirpy) theme.

## Local Development

Requires Ruby 3.1+ with Bundler 2+. `make check-toolchain` reports what is
missing; the Ruby bundled with macOS is too old for both.

```bash
make install   # install gems
make serve     # dev server with livereload
```

Visit http://127.0.0.1:4000/

`make test` runs the script tests and needs the Python dev requirements:

```bash
python3 -m pip install -r scripts/requirements-dev.txt
```
