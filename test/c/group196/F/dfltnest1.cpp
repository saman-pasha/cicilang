struct Ag {
    int x;
    const int &c = 5;
};
struct O { Ag g; int y; };
template <class T> struct P { Ag g; T y; };
namespace n { struct Q { Ag g; int y; }; }
int f() { O o; return o.y; }
int g() { P<int> o; return o.y; }
int h() { n::Q o; return o.y; }
int main() {
    struct W { Ag g; int y; }; W w; return w.y;
}
