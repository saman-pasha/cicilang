enum class E { }; int x; int arr[3]; namespace n_b { long E[4]; }
template < int * P > int t_b() { return 1; } template < long * P > int w() { return 2; }
int main_b_() { return t_b < & x > () + t_b < arr > () + w < n_b::E > (); }
int main() { return main_b_(); }
