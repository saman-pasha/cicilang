// a member operator beside the built-in one over a conversion to a pointer ([over.built]/12, /13; 1.6.214)
struct K { int a[4]; int operator[](unsigned long i) const { return a[i]; } operator const int *() const { return a; } }; struct L { int a[4]; int operator[](unsigned long i) const { return a[i] + 1; } operator int *() { return a; } int operator+(double) { return 7; } };
int main() { K k{{1, 2, 3, 4}}; L l{{1, 2, 3, 4}}; return k[1] * 10 + l[2] + (l + 1); }
