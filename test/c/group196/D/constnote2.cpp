// a division by a constexpr or a const zero (1.6.196)
constexpr int z = 0;
const int y = 0;
static_assert(1 / z, "b");
static_assert(1 / y, "b");
static_assert(1 % z == 2, "b");
