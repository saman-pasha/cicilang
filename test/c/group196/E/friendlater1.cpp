extern "C" int printf(const char *, ...);
template <class D> struct Crtp { friend bool operator==(const D &a, const D &b) { return a.val() == b.val(); } friend int plus(const D &a, int k) { return a.val() + k; } int tw() const { return static_cast<const D *>(this)->val() * 2; } }; struct Im : Crtp<Im> { int k; Im(int i) : k(i) {} int val() const { return k; } };
int main() { Im i(4), j(4); printf("%d %d %d\n", i == j, plus(i, 3), i.tw()); }
