module Parrygg
  class Provider < ::Provider
    PROVIDER_NAME = 'parrygg'
    FORMATTED_NAME = 'parry.gg'

    MATCH_STATE_IN_PROGRESS = 3
    MATCH_STATE_COMPLETED = 4

    class << self

      def base_url
        'https://parry.gg'
      end

      def tournaments(
        page:,
        cursor:,
        before_date: nil,
        after_date: nil,
        updated_after: nil,
        sort_order: nil
      )
        # As of July 2026, the Parrygg API doesn't support filtering by start
        # date so we can't really use before_date or after_date as intended. It
        # also doesn't support any useful sorting so we can't use sort_order.
        result = Gateway.with_retries(10) do
          Gateway.tournaments(
            batch_size: 20,
            cursor:,
            updated_after: after_date.present? && after_date > updated_after ? after_date : updated_after
          )
        end

        [result[:tournaments], result.dig(:paginationResponse, :nextCursor) || false]
      end

      def tournament(slug:)
        result = Gateway.with_retries(10) do
          Gateway.tournament(slug:)
        rescue Faraday::ResourceNotFound
          nil
        end

        result&.dig(:tournament)
      end

      def event_state(provider_event_id:)
        result = Gateway.with_retries(10) do
          Gateway.event(id: provider_event_id)
        end

        state = result.dig(:event, :state)

        # Map parrygg state to equivalent startgg state since that's what we've
        # always stored & reasoned about.
        Factory.event_state(state)
      end

      def event_entrants(provider_event_id:, game:, page:, cursor:)
        # Simulate a blank page after the first page to stop the loop, because
        # as of July 2026 parrygg doesn't currently paginate entrants.
        return [[], nil] if page > 1

        result = Gateway.with_retries(10) do
          Gateway.event_entrants(event_id: provider_event_id)
        end

        [result[:eventEntrants] || []]
      end

      def event_winner_entrant_id(provider_event_id:)
        result = Gateway.with_retries(10) do
          Gateway.event_placements(event_id: provider_event_id, page_size: 1, page_number: 1)
        end

        result[:results]&.first&.dig(:placement, :eventEntrant, :entrant, :id)
      end

      def in_progress_sets(provider_event_id:, batch_size:, page:)
        # Simulate a blank page after the first page to stop the loop, because
        # as of October 2026 parrygg doesn't currently paginate entrants.
        return nil if page > 1

        result = Gateway.with_retries(10) do
          Gateway.matches(event_id: provider_event_id, state: MATCH_STATE_IN_PROGRESS)
        end

        result[:matches]
      end

      def completed_sets(provider_event_id:, batch_size:, page:, updated_after: nil)
        # Simulate a blank page after the first page to stop the loop, because
        # as of October 2026 parrygg doesn't currently paginate entrants.
        return nil if page > 1

        result = Gateway.with_retries(10) do
          Gateway.matches(event_id: provider_event_id, state: MATCH_STATE_COMPLETED)
        end

        result[:matches]
      end

      def sleep_time
        0.1
      end

    end
  end
end
