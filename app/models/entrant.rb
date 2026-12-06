# == Schema Information
#
# Table name: entrants
#
#  id                  :bigint           not null, primary key
#  provider            :string
#  rank                :integer
#  seed                :integer
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  event_id            :bigint           not null
#  player2_id          :bigint
#  player_id           :bigint           not null
#  provider_entrant_id :string
#
# Indexes
#
#  idx_on_event_id_provider_provider_entrant_id_a7c486fb18  (event_id,provider,provider_entrant_id) UNIQUE
#  index_entrants_on_event_id                               (event_id)
#  index_entrants_on_event_id_and_rank                      (event_id,rank)
#  index_entrants_on_event_id_and_seed                      (event_id,seed)
#  index_entrants_on_player2_id                             (player2_id)
#  index_entrants_on_player_id                              (player_id)
#

class Entrant < ApplicationRecord
  belongs_to :player
  belongs_to :player2, class_name: 'Player', optional: true
  belongs_to :event

  def tag(twitter: false)
    player1_tag = if twitter && player.twitter_username.present?
      "#{player.twitter_tag} (@#{player.twitter_username})"
    elsif twitter
      player.twitter_tag
    else
      player.formatted_tag
    end

    return player1_tag unless player2.present?

    player2_tag = if twitter && player2.twitter_username.present?
      "#{player2.twitter_tag} (@#{player2.twitter_username})"
    elsif twitter
      player2.twitter_tag
    else
      player2.formatted_tag
    end

    "#{player1_tag} / #{player2_tag}"
  end
end
