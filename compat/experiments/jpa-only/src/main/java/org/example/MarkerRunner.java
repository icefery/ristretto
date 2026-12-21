package org.example;

import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

@Component
public class MarkerRunner implements ApplicationRunner {

    @Override
    public void run(ApplicationArguments args) {
        System.out.println("JPA_ONLY_DONE");
        System.exit(0);
    }
}
