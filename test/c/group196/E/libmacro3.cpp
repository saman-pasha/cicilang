#include <utility>
#include <string>
struct P : std::pair<int, double> { int k = 7; void show() const { println("{} {} {}", first, second, k); println("{}", this->first); } }; struct R : P { void show2() const { println("{}", second); } };
int main() { P p; p.first = 3; p.second = 4.5; p.show(); R r; r.second = 1.5; r.show2(); }
