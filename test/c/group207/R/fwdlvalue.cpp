#include <utility>
struct alt { double val; };
int main() {
    alt a{1.5};
    double &&r = std::forward<alt &>(a).val;
    return (int)r;
}
