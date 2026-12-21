object Hello {
  final case class Item(name: String, qty: Int)

  private val items = List(Item("apple", 3), Item("pear", 0), Item("plum", 5))

  def main(args: Array[String]): Unit = {
    val label: Item => String = item => s"${item.name}x${item.qty}"
    val kept = items.filter(item => item.qty > 0).map(label)
    assert(kept == List("applex3", "plumx5"), kept)

    val summary = items.head match {
      case Item(name, qty) if qty > 0 => s"$name:$qty"
      case Item(name, _)              => s"$name:none"
    }
    assert(summary == "apple:3", summary)

    println("SCALA212_OK")
  }
}
