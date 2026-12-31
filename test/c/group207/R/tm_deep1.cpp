template<int N> struct F{ static const int v=N*F<N-1>::v; };
int main(){ return F<3>::v; }
