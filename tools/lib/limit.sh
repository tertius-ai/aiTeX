# Sourced by the tool scripts: `limit SECONDS COMMAND [ARG...]` runs COMMAND
# with GNU `timeout`'s contract, including exit status 124 when the limit
# passes, which several scripts test for.
#
# GNU `timeout` is not part of macOS, and calling it directly made every
# differential check fail on a stock Mac before comparing anything: the
# reference and aiTeX runs both died with "command not found". Use `timeout`
# or Homebrew's `gtimeout` when present, and otherwise Perl, which macOS ships.
if command -v timeout >/dev/null 2>&1; then
  limit() { timeout "$@"; }
elif command -v gtimeout >/dev/null 2>&1; then
  limit() { gtimeout "$@"; }
else
  limit() {
    perl -e '
      my $seconds = shift;
      my $pid = fork;
      die "fork: $!\n" unless defined $pid;
      if ($pid == 0) { exec @ARGV or die "$ARGV[0]: $!\n" }
      $SIG{ALRM} = sub { kill "TERM", $pid; waitpid $pid, 0; exit 124 };
      alarm $seconds;
      waitpid $pid, 0;
      exit(($? & 127) ? 128 + ($? & 127) : $? >> 8);
    ' "$@"
  }
fi
