// AN RVALUE FOR A CONSTRUCTOR TEMPLATE'S REFERENCE PARAMETER (1.6.219)
template <class... Ts> int v(Ts &...xs) { return 1; }
int main() { return v(1); }
