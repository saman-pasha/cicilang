constexpr int f(int i, int j) { int k = i ? i : throw 1; k = j ? k : throw 2; while (k ? true : throw 3) { k--; } return k > 2 ? k : throw 4; } static_assert(f(1, 2) == 1);
