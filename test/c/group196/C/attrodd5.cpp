struct S { int n; int a[] __attribute__((counted_by())); };
struct T { int n; int a[] __attribute__((counted_by)); };
struct U { int n; int a[] __attribute__((counted_by(n))); };
int f() __attribute__((counted_by()));
int x __attribute__((overloadable()));
int y __attribute__((flag_enum(1)));
int z __attribute__((transparent_union(1)));
