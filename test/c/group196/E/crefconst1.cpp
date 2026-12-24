const int & t = 11; static_assert(t == 11); const auto & u = 12; static_assert(u == 12);
int main() { const int &k = 3; int a[t]; return sizeof(a) - 44; }
