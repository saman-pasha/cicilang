struct P { static const auto u = 7u; static const auto c = 'q'; static const auto d = 1.5; static auto w = 3; static const auto p = "s"; static const int k = 4; static const float f = 2.5f; };
template <int N> struct Q { static const auto u = N; static const auto d = 2.5; };
int main() { return P::u + P::c + Q<3>::u; }
