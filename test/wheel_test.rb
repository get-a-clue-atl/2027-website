require "test_helper"

class WheelTest < Minitest::Test
  def clues(n) = (1..n).to_h { ["_clues/c#{_1}.md", "---\ntitle: Clue #{_1}\norder: #{_1}\nshow: Arthur\nslug: arthur\nemoji: \"📚\"\n---\n"] }
  def wheel(**o) = Site.html(Site.build(**o), "/").at_css(".hub")
  def focusable(w) = w.css('a.ico:not([tabindex="-1"])')

  def test_before_shows_the_doors_twice
    w = wheel
    assert_equal 16, w.css(".slot").size
    assert_equal ["Register", "FAQ", "History", "Contact", "Countdown", "GAC Parents", "Manual", "Contact"],
                 focusable(w).map { _1["aria-label"] }, "Vanessa: the destination only, no show names"
    angles = w.css(".slot").map { _1["data-angle"].to_f }
    angles.each_with_index { |a, i| assert_in_delta (i + 0.5) * 22.5, a, 0.01 }
  end

  def test_after_uses_clues_at_any_count
    { 13 => 13, 3 => 12, 20 => 20 }.each do |n, total|
      w = wheel(config: {"phase" => "after"}, files: clues(n))
      assert_equal total, w.css(".slot").size, "#{n} clues"
      assert_equal n, focusable(w).size
      assert_equal "/clues/c1/", focusable(w).first["href"]
      assert_equal "Clue 1", focusable(w).first["aria-label"]
    end
  end

  def test_after_with_no_clues_falls_back_to_doors # Review Focus 2
    assert_equal 16, wheel(config: {"phase" => "after"}).css(".slot").size
  end

  def test_controls_are_accessible
    w = wheel
    assert_equal ["Turn the wheel left", "Turn the wheel right"], w.css("button.arrow").map { _1["aria-label"] }
    assert_nil w.at_css("a.sun"), "the sun spins the wheel now, it isn't a link"
    assert_equal "SPIN THE WHEEL!", w.at_css('button.sun[type="button"] .sun-label').text.strip
    assert_includes File.read(File.join(Site::ROOT, "assets/css/home.css")), "prefers-reduced-motion"
  end

  def test_focus_cannot_scroll_the_picture
    # overflow: hidden is still a scroll container, so tabbing to a slot under the bar
    # scrolled the stage and tore the scene apart. clip has no scroll position.
    stage = File.read(File.join(Site::ROOT, "assets/css/home.css"))[/^\.stage \{[^}]*\}/]
    assert_match(/overflow: clip;/, stage)
  end
end
