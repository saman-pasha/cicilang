struct K { enum { e = 8 }; }; enum { e = 2 }; enum { h = K::e }; struct L { enum { i = K::e }; }; int a[K::e]; const int j = K::e; template <int N> struct T { enum { v = N }; };
int main() { static_assert(h == 8); static_assert(L::i == 8); static_assert(sizeof a == 32); static_assert(j == 8); static_assert(T<K::e>::v == 8); switch (8) { case K::e: return 0; } return 1; }
