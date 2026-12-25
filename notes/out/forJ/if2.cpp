template <class T> struct Inc { typename T::type x; };
struct Plain { Inc<char> in; };
int main() { Plain p; return 0; }
