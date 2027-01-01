// a marked member whose size passes its data by its empty members: the class's size covers it (1.6.214)
extern "C" int printf(const char *, ...);
struct E {}; struct V { virtual ~V() {} };
#define M(n) [[no_unique_address]] E n;
struct W { W() {} char c; M(a) M(b) M(d) M(e) M(f) M(g) M(h) M(i) M(j) M(k) };
struct X : virtual V { [[no_unique_address]] W w; }; struct Y : X { char m; };
int main() { X x; Y y; printf("%zu %zu %zu %ld %ld\n", sizeof(W), sizeof(X), sizeof(Y), (char *) &x.w - (char *) &x, (char *) &y.m - (char *) &y); return 0; }
