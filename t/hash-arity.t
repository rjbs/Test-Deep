use strict;
use warnings;
use Test::More 0.88;
use if $ENV{AUTHOR_TESTING}, 'Test::Warnings';
use Test::Deep;

# Constructors must reject incomplete or over-specified expectations
# before a comparison can silently pass with missing assertions.
for my $case (
  [superhashof => \&superhashof],
  [subhashof => \&subhashof],
)
{
  my ($name, $constructor) = @$case;

  for my $args (
    [],
    [{a => 1}, {b => 2}],
    [{a => 1}, {b => 2}, {c => 3}],
  )
  {
    my $ok = eval { $constructor->(@$args); 1 };
    my $error = $@;
    ok(!$ok, "$name rejects " . @$args . " arguments at construction");
    like($error, qr/\Q${name}\E expects exactly one argument/,
      "$name reports the argument count contract");
  }

  # Check argument count, not type: this invocation previously constructed
  # the expectation even though subsequent comparison might be invalid.
  my $ok = eval { $constructor->(undef); 1 };
  ok($ok, "$name does not add an argument type check");
}

my $comparison = eval {
  eq_deeply({a => 1}, superhashof({a => 1}, {b => 2}));
};
my $error = $@;
ok(!$comparison, 'additional superhash assertion cannot silently false-pass');
like($error, qr/superhashof expects exactly one argument/,
  'bad superhash assertion errors before comparison');

ok(eq_deeply({a => 1, b => 2}, superhashof({a => 1})),
  'valid superhash comparison passes');
ok(!eq_deeply({a => 1}, superhashof({a => 1, b => 2})),
  'missing key fails valid superhash comparison');
ok(!eq_deeply({a => 2}, superhashof({a => 1})),
  'wrong value fails valid superhash comparison');
ok(eq_deeply({anything => 1}, superhashof({})),
  'empty superhash expectation remains valid');

ok(eq_deeply({a => 1}, subhashof({a => 1, b => 2})),
  'valid subhash comparison passes');
ok(!eq_deeply({a => 1, b => 2}, subhashof({a => 1})),
  'extra key fails valid subhash comparison');
ok(!eq_deeply({a => 2}, subhashof({a => 1})),
  'wrong value fails valid subhash comparison');
ok(eq_deeply({}, subhashof({a => 1})),
  'empty subhash remains valid');

ok(eq_deeply({outer => {a => 1, b => 2}},
  superhashof({outer => superhashof({a => 1})})),
  'nested valid superhash expectation remains valid');
ok(eq_deeply({outer => {a => 1}},
  subhashof({outer => subhashof({a => 1, b => 2})})),
  'nested valid subhash expectation remains valid');

done_testing;
