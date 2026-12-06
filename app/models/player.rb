# == Schema Information
#
# Table name: players
#
#  id                 :bigint           not null, primary key
#  name               :string
#  provider           :string
#  provider_user_slug :string
#  tag                :string
#  twitter_username   :string
#  created_at         :datetime         not null
#  updated_at         :datetime         not null
#  provider_player_id :string
#  provider_user_id   :string
#
# Indexes
#
#  gin_index_players_on_tag                          (tag) USING gin
#  index_players_on_provider_and_provider_player_id  (provider,provider_player_id) UNIQUE
#  index_players_on_provider_and_provider_user_id    (provider,provider_user_id) UNIQUE
#  index_players_on_provider_user_slug               (provider_user_slug)
#  index_players_on_tag                              (tag)
#

class Player < ApplicationRecord

  TWITTER_USERNAME_FALLBACKS = {
    'aklo' => 'NotAklo',
    'chem' => 'Chemjamin',
    'drephen' => 'Drephen',
    'epoodle' => 'RealEpoodle',
    'faust' => 'FaustSSBM',
    'fiction' => 'FictionIRL',
    'ginger' => 'SsbmGinger',
    'grab' => 'DthrowDtilt',
    'hungrybox' => 'LiquidHbox',
    'isai' => 'IsaiAlvaradoSSB',
    'joshman' => 'LilTrickshot',
    'jmook' => 'jakedirado',
    'junebug' => 'arJunebug',
    'kerokeroppi' => 'KeroKeroppi64',
    'kodorin' => 'KoDoRiNSSB',
    'krudo' => 'KrudoKyle',
    'kurabba' => 'Kurabba',
    'llod' => 'lloD74',
    'mang0' => 'C9Mang0',
    'mvlvchi' => '_mvlvchi_',
    'pewpewu' => '_PewPewU',
    'plup' => 'Plup_Club',
    'rapmonster' => 'Rap1238727',
    'sdj' => 'SDJ_SSBM',
    'sirmeris' => 'sirmeris',
    'soonsay' => 's00nsay',
    'stango' => 'StangoSSBM',
    'superboomfan' => 'SuPeRbOoMfAnSSB',
    'wizzrobe' => 'Wizzrobe',
    'zain' => 'ZainNaghmi'
  }

  ROMANIZED_TAG_FALLBACKS = {
    'シオン' => 'Shion'
  }

  has_many :entrants
  has_many :partner_entrants, class_name: 'Entrant', foreign_key: :player2_id
  has_many :events, through: :entrants
  has_many :player_subscriptions

  scope :tag_similar_to, ->(query) {
    quoted_query = ActiveRecord::Base.connection.quote_string(query)
    where('tag % :query', query:).order(Arel.sql("similarity(tag, '#{quoted_query}') desc"))
  }

  def twitter_url
    "https://twitter.com/#{twitter_username}" if twitter_username.present?
  end

  def twitter_username
    self[:twitter_username] || TWITTER_USERNAME_FALLBACKS[tag&.downcase]
  end

  def twitter_tag
    # Twitter treats words that start with $ as cashtags, so let's replace them
    # with S to avoid this.
    t = formatted_tag
    t&.start_with?('$') ? "S#{t[1..]}" : t
  end

  def formatted_tag
    return tag if tag.blank?
    return tag if tag.match?(/\p{Latin}/)

    romanized_tag = ROMANIZED_TAG_FALLBACKS.fetch(tag)
    romanized_tag.present? ? "#{romanized_tag} (#{tag})" : tag
  end

end
