// THE C LIBRARY'S RESULTS THAT ARE NO NEW MEMORY, IN C++ (1.6.83): a place in the array that bsearch searches and in the
// strings that the tokenizers and basename take, the caller's buffers, and the handles that closedir and dlclose consume
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <dirent.h>
#include <dlfcn.h>
#include <libgen.h>
static int icmp(const void *a, const void *b) { return *static_cast<const int *>(a) - *static_cast<const int *>(b); }
int main() {
  int keys[] = {1, 2, 3, 5, 8}; int key = 5;
  int *b = static_cast<int *>(std::bsearch(&key, keys, 5, sizeof(int), icmp));
  char t2[] = "x;y;z"; char *save; char *v = strtok_r(t2, ";", &save); char *w = strtok_r(nullptr, ";", &save);
  char t1[] = "a,b"; char *t = std::strtok(t1, ","); char *u = std::strtok(nullptr, ",");
  std::time_t z = 0; std::tm tmv; std::tm *g = gmtime_r(&z, &tmv); char tb[32]; char *a = asctime_r(g, tb);
  char path[] = "/usr/lib/x.so"; char *bn = basename(path);
  std::printf("%d %s %s %s %s %d %d %s %s\n", static_cast<int>(b - keys), v, w, t, u, g == &tmv, a == tb, bn, std::strerror(2));
  DIR *d = opendir(".");
  if (d) { std::printf("%d\n", readdir(d) != nullptr); closedir(d); }
  void *h = dlopen(nullptr, RTLD_NOW);
  if (h) { std::printf("%d\n", dlsym(h, "printf") != nullptr); dlclose(h); }
  return 0;
}
