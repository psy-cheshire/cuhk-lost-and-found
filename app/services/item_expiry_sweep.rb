class ItemExpirySweep
  CACHE_KEY = "items:expiry-sweep"
  INTERVAL = 1.hour

  def self.call(now: Time.current)
    Rails.cache.fetch(CACHE_KEY, expires_in: INTERVAL) do
      Item.expire_due!(at: now)
      true
    end
  end
end
