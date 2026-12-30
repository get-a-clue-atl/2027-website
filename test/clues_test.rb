require "test_helper"

class CluesTest < Minitest::Test
  CLUE = ->(title, order, show = "Arthur") { "---\ntitle: #{title}\n#{"order: #{order}\n" if order}show: #{show}\nslug: arthur\nemoji: \"📚\"\n---\nClue body for #{title}.\n" }
  FILES = {"_clues/second.md" => CLUE["Clue the Second", 2], "_clues/first.md" => CLUE["Clue the First", 1],
           "_clues/end.md" => CLUE["Clue the End", nil]}

  def test_index_lists_clues_in_order
    d = Site.html(Site.build(config: {"phase" => "after"}, files: FILES), "/clues/")
    assert_equal ["Clue the First", "Clue the Second", "Clue the End"], d.css("main li a").map { _1.text.strip }
    assert_equal "/clues/first/", d.at_css("main li a")["href"]
  end

  def test_clue_page
    d = Site.html(Site.build(config: {"phase" => "after"}, files: FILES), "/clues/first/")
    assert_equal "Clue the First", d.at_css("h1.sky-title").text.strip
    assert_includes d.text, "Clue body for Clue the First."
    assert d.at_css(".art-emoji")
  end

  def test_no_clues_yet # Review Focus 2
    assert_includes Site.html(Site.build(config: {"phase" => "after"}), "/clues/").text, "Clues appear here after the hunt"
  end
end
