template<class T> struct O{ T v; template<class U> O(U u) { v = u; } };
int f(O<int>){return 1;}
int f(O<const char*>){return 2;}
int main(){ return f(3); }
