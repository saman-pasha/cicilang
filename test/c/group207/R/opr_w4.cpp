typedef int *IP; typedef void *VP;
struct S{
  void*operator new(int);
  int *operator new[](unsigned long);
  void *operator new(unsigned long, int);
  void *operator new();
  void operator delete(int *);
  int operator delete[](void *);
  void operator delete();
  void *operator new(unsigned long = 5);
  void operator delete(void * = 0);
  void *operator new[](unsigned int);
  VP operator new(unsigned long, char);
  IP operator new(unsigned long, long);
  void operator delete(void *, unsigned long);
  template <class T> void *operator new(unsigned long, T);
};
