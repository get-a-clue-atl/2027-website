require "test_helper"

class CountdownTest < Minitest::Test
  def page(**o) = Site.html(Site.build(**o), "/countdown/")

  def test_before_runs_the_countdown
    assert_equal "2027-04-03", page.at_css("[data-countdown]")["data-countdown"]
    d = page(config: {"hunt" => {"date" => "TBD"}})
    assert_equal "TBD", d.at_css("[data-countdown]")["data-countdown"]
    assert_equal "SOON!", d.at_css("[data-countdown]").text.strip
    assert d.at_css('script[type="module"][src="/assets/js/countdown.mjs"]')
    assert_includes d.text, "Spring 2027, exact date coming soon"
  end

  def test_game_and_after
    assert_includes page(config: {"phase" => "game"}).text, "TODAY!"
    assert page(config: {"phase" => "after"}).at_css('a[href="/clues/"]')
  end
end
