#!/usr/bin/env perl
use strict;
use warnings;
use Text::CSV;


my $csv = Text::CSV->new({
    binary    => 1,
    auto_diag => 1,
}) or die "Cannot create CSV object: " . Text::CSV->error_diag();

open my $fh_in, '<', 'app.log'
    or die "Cannot open app.log: $!";

open my $fh_out, '>', 'output.csv'
    or die "Cannot open output.csv: $!";

$csv->say($fh_out, ['timestamp', 'level', 'message']);

my $regex = qr/
    ^
    (\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}(?:\.\d+)?(?:Z|[+-]\d{2}:?\d{2})?)  # timestamp
    \s+
    ([A-Z]+)                                                                     # level
    \s+
    (.*)                                                                         # message
    $
/x;

while (my $line = <$fh_in>) {
    chomp $line;
    next if $line =~ /^\s*$/; 

    if ($line =~ $regex) {
        my ($timestamp, $level, $message) = ($1, $2, $3);
        $csv->say($fh_out, [$timestamp, $level, $message]);
    } else {
        warn "Skipping unparseable line: $line\n";
    }
}

close $fh_in;
close $fh_out;

print "Parsed successfully. Output written to output.csv\n";