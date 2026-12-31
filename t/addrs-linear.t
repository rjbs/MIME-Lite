#!/usr/bin/perl
use strict;
use warnings;

use MIME::Lite;
use Test::More;
use Time::HiRes ();

$MIME::Lite::VANILLA  = 1;
$MIME::Lite::PARANOID = 1;

plan skip_all => "timing tests run only when AUTHOR_TESTING is set"
  unless $ENV{AUTHOR_TESTING};

# The timing cases here compare a large input to one twice its size. Linear code
# takes about twice as long on the larger one; quadratic code takes about four
# times as long. We fail if it takes more than three times as long.
sub runs_in_linear_time {
  my ($code, $n, $desc) = @_;

  my $time = sub {
    my ($size) = @_;
    my $start = Time::HiRes::time();
    $code->($size);
    return Time::HiRes::time() - $start;
  };

  $time->($n); # warm up
  my $small = $time->($n);
  my $large = $time->($n * 2);

  cmp_ok($large, '<', 3 * $small + 0.05, $desc)
    or diag sprintf "size %d: %.3fs; size %d: %.3fs", $n, $small, 2*$n, $large;
}

# GH#23: one long word, then an angle-bracket that is not a valid address. The
# phrase pattern used to backtrack over the word at every position.
runs_in_linear_time(
  sub {
    my ($n) = @_;
    eval { MIME::Lite::my_extract_only_addrs(('a' x $n) . ' <a b@c.example>') };
  },
  4_000,
  "a long word before an invalid <...>",
);

# and the same for a long quoted string, which the earlier fix addressed — kept
# here so that a future change cannot quietly bring it back.
runs_in_linear_time(
  sub {
    my ($n) = @_;
    eval { MIME::Lite::my_extract_only_addrs(('"' . ('q' x $n) . '"') . ' <a b@c.example>') };
  },
  2_000,
  "a long quoted string before an invalid <...>",
);

# A phrase that does parse must still parse, atomically or not.
is(
  join(' ', map {"<$_>"} MIME::Lite::my_extract_only_addrs(
    'Joe Q. Public <jqp@example.com>, "Me" <me@myhost.com>'
  )),
  '<jqp@example.com> <me@myhost.com>',
  "a phrase with an obsolete bare dot still parses",
);

done_testing;
