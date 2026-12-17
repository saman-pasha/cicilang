// A member function that returns a reference or a pointer to an array, its
// qualifiers inside its declarator's parentheses (1.6.164).
#include <cstdio>
#include <utility>
struct B {
    int b[3] = {1, 2, 3};
    const int (&view() const)[3] { return b; }
    int (&get())[3] { return b; }
    int (&ref() &)[3] { return b; }
    int (&&take() &&)[3] { return std::move(b); }
    int (*ptr() const)[3] { return const_cast<int (*)[3]>(&b); }
    int (&at())[3] { return b; }
    const int (&at() const)[3] { return b; }
    const int (&cv() const volatile)[3];
    const int (&out() const)[3];
};
const int (&B::cv() const volatile)[3] { return const_cast<const int (&)[3]>(b); }
const int (&B::out() const)[3] { return b; }
template <class T> struct W {
    T w[2] = {T(5), T(6)};
    const T (&items() const)[2] { return w; }
};
int main() {
    B x;
    const B &y = x;
    x.get()[0] = 7;
    x.at()[1] = 8;
    std::printf("%d %d %d %zu\n", y.view()[1], x.get()[2], x.ref()[0], sizeof x.view());
    std::printf("%d %d %d %d\n", B().take()[2], (*y.ptr())[0], y.at()[1], y.cv()[2]);
    std::printf("%d %zu\n", y.out()[0], sizeof y.out());
    W<int> w;
    const W<int> &cw = w;
    std::printf("%d %d\n", cw.items()[0], cw.items()[1]);
    return 0;
}
