# frozen_string_literal: true
require 'test/unit'
require 'abbrev'

class TestAbbrev < Test::Unit::TestCase
  def test_abbrev
    words = %w[summer winter win ruby rules]

    assert_equal({
        "rub"    => "ruby",
        "ruby"   => "ruby",
        "rul"    => "rules",
        "rule"   => "rules",
        "rules"  => "rules",
        "s"      => "summer",
        "su"     => "summer",
        "sum"    => "summer",
        "summ"   => "summer",
        "summe"  => "summer",
        "summer" => "summer",
        "win"    => "win",
        "wint"   => "winter",
        "winte"  => "winter",
        "winter" => "winter",
      }, words.abbrev)

    assert_equal({
        "rub"    => "ruby",
        "ruby"   => "ruby",
        "rul"    => "rules",
        "rule"   => "rules",
        "rules"  => "rules",
      }, words.abbrev('ru'))

    assert_equal words.abbrev,       Abbrev.abbrev(words)
    assert_equal words.abbrev('ru'), Abbrev.abbrev(words, 'ru')
  end

  def test_abbrev_lf
    words = ["abc", "abc\nd", "de"]

    assert_equal({
        "abc"     => "abc",
        "abc\n"   => "abc\nd",
        "abc\nd"  => "abc\nd",
        "d"       => "de",
        "de"      => "de",
      }, words.abbrev)

    assert_equal({
        "d"       => "de",
        "de"      => "de",
      }, words.abbrev('d'))
  end

  def test_literal_prefix_in_multibyte_encodings
    words = %w[ruby rules math]
    expected = {
      "rub" => "ruby", "ruby" => "ruby",
      "rul" => "rules", "rule" => "rules", "rules" => "rules"
    }

    %w[UTF-16LE UTF-16BE UTF-32LE UTF-32BE].each do |encoding|
      encoded_words = words.map { |word| word.encode(encoding) }
      encoded_expected = {}
      expected.each do |key, word|
        encoded_expected[key.encode(encoding)] = word.encode(encoding)
      end
      assert_equal(encoded_expected,
                   Abbrev.abbrev(encoded_words, "ru".encode(encoding)),
                   encoding)
    end
  end

  def test_literal_prefix_keeps_regexp_metacharacters_literal
    words = %w[a.b axb]
    assert_equal({"a." => "a.b", "a.b" => "a.b"}, Abbrev.abbrev(words, "a."))
    assert_equal(Abbrev.abbrev(words), Abbrev.abbrev(words, ""))
    assert_equal({"ax" => "axb", "axb" => "axb"}, Abbrev.abbrev(words, /\Aax/))
  end
end
