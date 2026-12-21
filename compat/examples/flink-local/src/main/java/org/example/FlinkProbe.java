package org.example;

import org.apache.flink.streaming.api.environment.StreamExecutionEnvironment;

public final class FlinkProbe {

    public static void main(String[] args) throws Exception {
        StreamExecutionEnvironment environment = StreamExecutionEnvironment.createLocalEnvironment(1);
        environment.fromElements("a", "b", "a").map(String::toUpperCase).print();
        environment.execute("flink-probe");
        System.out.println("FLINK_DONE");
    }
}
