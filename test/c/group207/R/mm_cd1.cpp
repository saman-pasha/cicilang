template <class T> struct Q { T v; constexpr ~Q() {} };
Q<int> *p; Q<char> q{1};
int main() { return q.v - 1; }
