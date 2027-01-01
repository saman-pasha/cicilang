#include <functional>
int main() { std::function<int(int)> t; { int k = 7; auto f = std::bind(std::minus<int>{}, std::placeholders::_1, std::ref(k)); t = f; } return t(5) + 10; }
