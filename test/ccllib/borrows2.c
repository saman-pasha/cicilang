/* containers of borrows, the rest (1.6.153; the owner's decision of 2026-12-15, CCLLIB.md's decision 2): lists, forward
   lists, arrays, sets, tuples, variants, unique_ptrs, shared_ptrs, weak_ptrs and spans of `const char *', each a
   borrow of the sources that it is given -- a static text and a local buffer of main's, which outlives each use. A
   set of pointers into one text is ordered by their places in it */
#include <stdio.h>
#include <list.pl>
#include <forward_list.pl>
#include <array.pl>
#include <set.pl>
#include <tuple.pl>
#include <variant.pl>
#include <memory.pl>
#include <span.pl>
#include <vector.pl>
static const char text[] = "abcdefgh";
static void tell_int(const int *x) { printf("int %d\n", *x); }
static void tell_ptr_const_char(const char *const *s) { printf("text %s\n", *s); }
int main(void) {
    char local[16] = "local";
    list<const char *> l;
    push(l, text + 2); push_front(l, local); push(l, "lit");
    printf("list:");
    for (size_t p = begin(l); p != end(l); p = next(l, p)) printf(" %s", l[p]);
    printf(" | %zu\n", len(l));
    forward_list<const char *> fl;
    push_front(fl, local); push_front(fl, text + 5);
    printf("forward_list: %s\n", front(fl));
    array<const char *, 3> a = [local, text, "lit"];
    printf("array: %s %s %s\n", a[0], a[1] + 3, a[2]);
    set<const char *> s;
    insert(s, text + 4); insert(s, text + 1); insert(s, text + 6); insert(s, text + 1);
    printf("set:");
    for (size_t p = begin(s); p != end(s); p = next(s, p)) printf(" %c", *key(s, p));
    printf(" | %zu\n", len(s));
    tuple<const char *, int> t = {local, 3};
    printf("tuple: %s %d\n", get<0>(t), get<1>(t));
    variant<int, const char *> v;
    (void)emplace<1>(v, local);
    visit<tell>(v);
    (void)emplace<0>(v, 9);
    visit<tell>(v);
    unique_ptr<const char *> u = make_unique<const char *>(local);
    printf("unique: %s\n", *u);
    shared_ptr<const char *> sh = make_shared<const char *>(text + 6);
    weak_ptr<const char *> wk = sh;
    printf("shared: %s %ld %d\n", *sh, use_count(sh), expired(wk));
    vector<const char *> names;
    push(names, local); push(names, text + 7);
    span<const char *> sp = names;
    printf("span: %zu %s %s\n", len(sp), sp[0], sp[1]);
    return 0;
}
