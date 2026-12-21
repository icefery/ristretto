import io.ktor.server.application.*
import io.ktor.server.engine.*
import io.ktor.server.netty.*
import io.ktor.server.response.*
import io.ktor.server.routing.*

fun main() {
    embeddedServer(Netty, port = 18084, host = "127.0.0.1") {
        routing {
            get("/ping") {
                call.respondText("pong")
            }
        }
    }.start(wait = true)
}
