// CASTS TO A CLASS BY ITS PATH FROM THE FILE'S SCOPE (1.6.219)
struct S { int v; }; S f() { return S{1}; }
struct K { K(int, int); }; namespace n { struct K2 { K2(int, int); }; }
void t8() { auto m = ::K(f()); }
void t9() { auto m = n::K2(f()); }
void ta() { auto m = ::n::K2(f()); }
void tb() { auto m = static_cast<::n::K2>(f()); }
int main() { return 0; }
