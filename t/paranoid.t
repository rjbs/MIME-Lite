use strict;
use warnings;
use Test::More;

# PARANOID has to be set before MIME::Lite is loaded, because that's when it
# decides whether to load the optional modules.
BEGIN { $MIME::Lite::PARANOID = 1 }
use MIME::Lite;

sub module_is_unused {
  my ($module, $desc) = @_;
  (my $file = "$module.pm") =~ s{::}{/}g;
  ok(!$INC{$file}, $desc);
}

module_is_unused('Mail::Address',     "Mail::Address is not loaded");
module_is_unused('MIME::Types',       "MIME::Types is not loaded");
module_is_unused('MIME::Base64',      "MIME::Base64 is not loaded");
module_is_unused('MIME::QuotedPrint', "MIME::QuotedPrint is not loaded");

is(
  \&MIME::Lite::extract_only_addrs,
  \&MIME::Lite::my_extract_only_addrs,
  "extract_only_addrs is the built-in parser",
);

done_testing;
