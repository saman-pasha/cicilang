// the twin of readfirst.c over std::string and std::string_view
#include <cstdio>
#include <string>
#include <string_view>
int main() {
    std::string s = "abc";
    s.append(s.c_str() + 1);
    printf("%s %zu\n", s.c_str(), s.size());
    std::string_view v = s;
    s.append(v);
    printf("%s %zu\n", s.c_str(), s.size());
    s.insert(0, s.c_str() + 3);
    printf("%s %zu\n", s.c_str(), s.size());
    s.replace(0, 2, s.c_str() + 4, 2);
    printf("%s %zu\n", s.c_str(), s.size());
    std::string_view w = s;
    s.append(w, 3);
    printf("%s %zu\n", s.c_str(), s.size());
    std::string_view x = s;
    s.insert(1, x, 2, 3);
    printf("%s %zu\n", s.c_str(), s.size());
    s.append(s.c_str(), 2);
    printf("%s %zu\n", s.c_str(), s.size());
    s.assign(s.c_str() + 1);
    printf("%s %zu\n", s.c_str(), s.size());
    std::string t = "0123456789abcdefghij";
    for (int i = 0; i < 4; i++) t.append(t.c_str() + i);
    printf("%zu %.12s\n", t.size(), t.c_str() + 40);
    return 0;
}
