package org.example;

import java.util.Arrays;
import org.apache.spark.SparkConf;
import org.apache.spark.api.java.JavaSparkContext;

public final class SparkProbe {

    public static void main(String[] args) {
        SparkConf configuration = new SparkConf().setMaster("local[1]").setAppName("spark-probe").set("spark.ui.enabled", "false");
        try (JavaSparkContext context = new JavaSparkContext(configuration)) {
            long count = context.parallelize(Arrays.asList(1, 2, 3)).count();
            System.out.println("SPARK_COUNT=" + count);
        }
    }
}
