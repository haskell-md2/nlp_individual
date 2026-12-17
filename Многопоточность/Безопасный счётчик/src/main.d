import std.stdio;
import core.thread;
import core.atomic;

shared int sharedCounter = 0;

enum int THREAD_COUNT = 5;
enum int INCREMENTS_PER_THREAD = 1000;

void main() {
    Thread[] threads;


    foreach (i; 0 .. THREAD_COUNT) {
        auto t = new Thread({
            foreach (j; 0 .. INCREMENTS_PER_THREAD) {

                sharedCounter.atomicOp!"+="(1);
            }
        });
        t.start();
        threads ~= t;
    }

    foreach (t; threads) {
        t.join();
    }

    writeln("Final counter value: ", sharedCounter.atomicLoad());
}