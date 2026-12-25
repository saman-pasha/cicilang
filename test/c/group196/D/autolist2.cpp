#include <initializer_list>
int f2() { auto x = { 1 2 }; return x.size(); }
int f3() { auto x = { 1, 2 3 }; auto y = { 1, 2 }; return y.size(); }
int f4() { for (auto v : { 1 2 }) ; return 0; }
auto g = { 1 2 };
int f6() { auto x{ 1 2 }; auto y{ 1, 2 }; return 0; }
