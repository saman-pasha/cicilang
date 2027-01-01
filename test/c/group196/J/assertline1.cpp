// two assertions on one line, each its own words (1.6.214)
static_assert(sizeof(int) == 3 + 2); static_assert(sizeof(long) == 3 + 2); static_assert(1 == 2); static_assert(1 == 3);
union U { int a; }; union W : U { };
