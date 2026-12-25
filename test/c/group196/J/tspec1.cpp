// an explicit specialization that is none of its template's
template<class T> T tf(T t) { return t; }
template<class T, class U> int tg(T t, U *u);
template<> int tf<int>(float);
template<> int tf<int>(int);
template<> int tf(int, int);
template<> char tf(char);
template<> int tg<int, char>(int, char);
template<> int tg<int, char>(int, char *);
template<> int tg<int>(int, long *);
template<> float tf<int>(int) { return 1; }
template<> int tn<int>(int);
template<> int ordinary(int);
int main() { return 0; }
