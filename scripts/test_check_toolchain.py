"""Tests for scripts/check-toolchain.rb and its wiring into the Jekyll make targets.

The Ruby and Bundler outputs used as fixtures are copied verbatim from real
commands: `bundle --version` under ruby@3.4 and under the macOS system Ruby
2.6 with Bundler 1.17.
"""
import os
import shlex
import shutil
import subprocess
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).resolve().parent.parent
SCRIPT = REPO_ROOT / "scripts" / "check-toolchain.rb"
MAKE_TARGETS_NEEDING_BUNDLER = ["install", "serve", "serve-drafts", "build", "prod", "check"]
RUBY_PIN = (REPO_ROOT / ".ruby-version").read_text().strip()
MISE_SHIMS = Path.home() / ".local/share/mise/shims"

REQUIREMENT = "Ruby 3.1+ with Bundler 2+"
BUNDLER_4_OUTPUT = "4.0.23\n"
BUNDLER_1_17_OUTPUT = "Bundler version 1.17.2\n"
BUNDLER_1_17_BESIDE_FOREIGN_LOCKFILE = (
    "Could not find 'bundler' (4.0.23) required by your Gemfile.lock. "
    "(Gem::GemNotFoundException)\n"
)


def _minor(version):
    parts = version.strip().split(".")
    if len(parts) < 2 or not all(part.isdigit() for part in parts[:2]):
        return None
    return int(parts[0]), int(parts[1])


def _ruby_version(ruby):
    result = subprocess.run([str(ruby), "-e", "print RUBY_VERSION"], capture_output=True, text=True)
    return result.stdout.strip() if result.returncode == 0 else ""


def _ruby_at_least_3_1(ruby):
    minor = _minor(_ruby_version(ruby)) if ruby else None
    return ruby if minor and minor >= (3, 1) else None


SYSTEM_RUBY = Path("/usr/bin/ruby")
OLD_RUBY = str(SYSTEM_RUBY) if SYSTEM_RUBY.exists() and _minor(_ruby_version(SYSTEM_RUBY)) == (2, 6) else None


def write_stub(directory, name, body):
    path = directory / name
    path.write_text(f"#!/bin/sh\n{body}\n")
    path.chmod(0o755)
    return path


def bundler_stub(tmp_path, name, stdout="", stderr="", status=0):
    lines = []
    if stdout:
        lines.append(f"printf '%s' {shlex.quote(stdout)}")
    if stderr:
        lines.append(f"printf '%s' {shlex.quote(stderr)} >&2")
    lines.append(f"exit {status}")
    return write_stub(tmp_path, f"bundle-{name}", "; ".join(lines))


def run_check(ruby, bundle):
    return subprocess.run([str(ruby), str(SCRIPT), str(bundle)], capture_output=True, text=True)


def make(target, ruby, bundle, log=None):
    env = dict(os.environ, BUNDLE_CALL_LOG=str(log) if log else "")
    return subprocess.run(
        ["make", target, f"RUBY={ruby}", f"BUNDLE={bundle}"],
        cwd=REPO_ROOT,
        env=env,
        capture_output=True,
        text=True,
    )


def run_make(*args):
    return subprocess.run(["make", *args], cwd=REPO_ROOT, capture_output=True, text=True)


def recording_bundler(tmp_path):
    # Answers the version probe; logs every other invocation with its full
    # argument list.
    body = (
        'if [ "$1" = "--version" ]; then printf "4.0.23\\n"; exit 0; fi\n'
        '[ -n "$BUNDLE_CALL_LOG" ] && printf "%s\\n" "$*" >> "$BUNDLE_CALL_LOG"'
    )
    return write_stub(tmp_path, "bundle-record", body)


class TestCheckToolchainScript:
    def test_modern_ruby_and_bundler_pass_silently(self, tmp_path):
        ruby = _ruby_at_least_3_1(shutil.which("ruby"))
        if not ruby:
            pytest.skip("needs Ruby 3.1+ on PATH")
        result = run_check(ruby, bundler_stub(tmp_path, "modern", stdout=BUNDLER_4_OUTPUT))
        assert result.returncode == 0, result.stderr
        assert result.stdout == ""
        assert result.stderr == ""

    def test_bundler_1_17_fails_and_reports_the_version_found(self, tmp_path):
        bundle = bundler_stub(tmp_path, "old", stdout=BUNDLER_1_17_OUTPUT)
        result = run_check(shutil.which("ruby"), bundle)
        assert result.returncode != 0
        assert REQUIREMENT in result.stderr
        assert f"Found Bundler 1.17.2 at {bundle}" in result.stderr

    def test_bundler_that_cannot_start_fails_without_a_backtrace(self, tmp_path):
        bundle = bundler_stub(
            tmp_path, "broken", stderr=BUNDLER_1_17_BESIDE_FOREIGN_LOCKFILE, status=1
        )
        result = run_check(shutil.which("ruby"), bundle)
        assert result.returncode != 0
        assert REQUIREMENT in result.stderr
        assert f"Found no usable Bundler at {bundle}" in result.stderr
        assert "check-toolchain.rb:" not in result.stderr

    def test_missing_bundler_fails_without_a_backtrace(self, tmp_path):
        result = run_check(shutil.which("ruby"), tmp_path / "not-installed-bundle")
        assert result.returncode != 0
        assert REQUIREMENT in result.stderr
        assert "check-toolchain.rb:" not in result.stderr

    def test_ruby_2_6_fails_and_reports_the_version_found(self, tmp_path):
        if not OLD_RUBY:
            pytest.skip("needs a Ruby older than 3.1, e.g. the macOS system Ruby")
        result = run_check(OLD_RUBY, bundler_stub(tmp_path, "modern", stdout=BUNDLER_4_OUTPUT))
        assert result.returncode != 0
        assert REQUIREMENT in result.stderr
        assert f"Found Ruby {_ruby_version(OLD_RUBY)} at " in result.stderr
        assert "Found Bundler" not in result.stderr


class TestMakeTargetsRunTheCheckFirst:
    @pytest.mark.parametrize("target", MAKE_TARGETS_NEEDING_BUNDLER)
    def test_failed_check_stops_the_target_before_bundler_runs(self, tmp_path, target):
        ruby = write_stub(tmp_path, "ruby-failing", 'echo "toolchain check failed" >&2; exit 1')
        bundle = recording_bundler(tmp_path)
        log = tmp_path / "bundle.log"
        result = make(target, ruby, bundle, log)
        assert result.returncode != 0
        assert "toolchain check failed" in result.stderr
        assert not log.exists()

    def test_passed_check_lets_the_target_reach_bundler(self, tmp_path):
        ruby = write_stub(tmp_path, "ruby-passing", "exit 0")
        bundle = recording_bundler(tmp_path)
        log = tmp_path / "bundle.log"
        result = make("build", ruby, bundle, log)
        assert result.returncode == 0, result.stderr
        assert log.read_text().splitlines() == ["exec jekyll build"]

    def test_install_isolates_gems_before_installing(self, tmp_path):
        ruby = write_stub(tmp_path, "ruby-passing", "exit 0")
        bundle = recording_bundler(tmp_path)
        log = tmp_path / "bundle.log"
        result = make("install", ruby, bundle, log)
        assert result.returncode == 0, result.stderr
        assert log.read_text().splitlines() == [
            "config set --local path vendor/bundle",
            "install",
        ]

    def test_system_ruby_2_6_is_stopped_before_bundler_runs(self, tmp_path):
        if not OLD_RUBY:
            pytest.skip("needs a Ruby older than 3.1, e.g. the macOS system Ruby")
        bundle = recording_bundler(tmp_path)
        log = tmp_path / "bundle.log"
        result = make("serve", OLD_RUBY, bundle, log)
        assert result.returncode != 0
        assert REQUIREMENT in result.stderr
        assert not log.exists()


class TestToolchainDefaults:
    def test_defaults_prefer_mise_shims_when_present(self):
        if not (MISE_SHIMS / "ruby").exists():
            pytest.skip("needs mise shims installed")
        dry = run_make("-n", "check-toolchain")
        assert dry.returncode == 0, dry.stderr
        assert "mise/shims/ruby" in dry.stdout
        assert "mise/shims/bundle" in dry.stdout

    def test_defaults_fall_back_to_path_commands_without_shims(self, tmp_path):
        dry = run_make("-n", "check-toolchain", f"MISE_SHIMS={tmp_path / 'absent'}")
        assert dry.returncode == 0, dry.stderr
        assert f"{tmp_path / 'absent'}" not in dry.stdout
        assert "ruby scripts/check-toolchain.rb" in dry.stdout

    def test_command_line_overrides_still_win(self, tmp_path):
        ruby = write_stub(tmp_path, "ruby-cli", "exit 0")
        dry = run_make("-n", "check-toolchain", f"RUBY={ruby}")
        assert dry.returncode == 0, dry.stderr
        assert str(ruby) in dry.stdout


class TestBootstrap:
    def _bootstrap_with(self, tmp_path, brew_body):
        brew = write_stub(tmp_path, "brew", brew_body)
        mise = write_stub(
            tmp_path,
            "mise",
            '[ -n "$STUB_LOG" ] && printf "%s\\n" "$*" >> "$STUB_LOG"; exit 0',
        )
        log = tmp_path / "stub.log"
        result = subprocess.run(
            ["make", "bootstrap", f"BREW={brew}", f"MISE={mise}"],
            cwd=REPO_ROOT,
            env=dict(os.environ, STUB_LOG=str(log)),
            capture_output=True,
            text=True,
        )
        return result, log

    def test_installs_mise_then_pins_the_pinned_ruby(self, tmp_path):
        brew_body = (
            'if [ "$1" = "list" ]; then exit 1; fi; '
            '[ -n "$STUB_LOG" ] && printf "%s\\n" "$*" >> "$STUB_LOG"; exit 0'
        )
        result, log = self._bootstrap_with(tmp_path, brew_body)
        assert result.returncode == 0, result.stderr
        calls = log.read_text().splitlines()
        assert "install mise" in calls
        assert "settings set idiomatic_version_file_enable_tools ruby" in calls
        assert "settings set not_found_system_fallback false" in calls
        assert "settings set ruby.github_attestations false" in calls
        assert f"install ruby@{RUBY_PIN}" in calls
        assert f"use --global ruby@{RUBY_PIN}" in calls
        # brew is only asked to install mise because the list probe failed
        assert "list --formula mise" not in calls or calls.index("install mise") > 0

    def test_skips_the_brew_install_when_mise_is_already_installed(self, tmp_path):
        brew_body = 'if [ "$1" = "list" ]; then exit 0; fi\n[ -n "$STUB_LOG" ] && printf "%s\\n" "$*" >> "$STUB_LOG"; exit 0'
        result, log = self._bootstrap_with(tmp_path, brew_body)
        assert result.returncode == 0, result.stderr
        assert "install mise" not in log.read_text().splitlines()

    def test_fails_when_homebrew_is_missing(self, tmp_path):
        result = subprocess.run(
            ["make", "bootstrap"],
            cwd=REPO_ROOT,
            env=dict(os.environ, PATH="/usr/bin:/bin"),
            capture_output=True,
            text=True,
        )
        assert result.returncode != 0
        assert "Homebrew is required" in result.stdout + result.stderr


class TestDefaultTestEntryCollectsThisFile:
    def test_make_test_collects_this_file(self):
        dry_run = subprocess.run(["make", "-n", "test"], cwd=REPO_ROOT, capture_output=True, text=True)
        assert dry_run.returncode == 0, dry_run.stderr
        pytest_command = shlex.split(dry_run.stdout.strip().splitlines()[-1])
        assert "pytest" in pytest_command
        collected = subprocess.run(
            [*pytest_command, "--collect-only", "-q"], cwd=REPO_ROOT, capture_output=True, text=True
        )
        assert collected.returncode == 0, collected.stderr
        assert Path(__file__).name in collected.stdout
