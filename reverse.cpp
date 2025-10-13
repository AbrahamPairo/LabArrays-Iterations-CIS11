// reverse.cpp
extern "C" {
    void reverse(long* numbers, long count) {
        long i = 0, j = count - 1;
        while (i < j) {
            long tmp = numbers[i];
            numbers[i] = numbers[j];
            numbers[j] = tmp;
            ++i;
            --j;
        }
    }
}

