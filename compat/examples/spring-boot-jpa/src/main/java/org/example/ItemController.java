package org.example;

import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class ItemController {

    private final ItemRepository repository;

    public ItemController(ItemRepository repository) {
        this.repository = repository;
    }

    @GetMapping("/ping")
    public String ping() {
        return "pong";
    }

    @GetMapping("/items")
    public List<Item> items() {
        return repository.findAll();
    }

    @PostMapping("/items")
    public Item create(@RequestParam String name) {
        return repository.save(new Item(name));
    }

    @GetMapping("/count")
    public long count() {
        return repository.count();
    }
}
