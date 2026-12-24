bool f() { bool b = [] {}; return b; }
bool b = [] {};
bool b2 = []() { return 1; };
auto l = [](int) {};
bool b3 = l;
int main() { return f() + b + b2 + b3; }
