// a class template that its header declares and never defines, each use a specialization: its name before `<' in an expression
#include <cstdio>
#include <locale>
using std::ctype;
int main() {
    const std::ctype_base::mask *t = std::ctype<char>::classic_table(); std::locale::id *p = &std::numpunct<char>::id, *q = &std::codecvt<char, char, std::mbstate_t>::id;
    std::printf("%d %d %d\n", (int)ctype<char>::table_size, (t['3'] & std::ctype_base::digit) != 0, p != q); std::ctype<char>::char_type c = 'x'; std::putchar(c); std::putchar('\n'); return 0;
}
