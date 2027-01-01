int f(void *p __attribute__((pass_object_size(0))));
int f(void *p __attribute__((pass_object_size(1))));
int g(void *p __attribute__((pass_object_size(0))));
int g(void *p);
int h(void *p __attribute__((pass_object_size(0), pass_object_size(0))));
