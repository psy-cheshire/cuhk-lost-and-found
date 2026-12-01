class Zone < ApplicationRecord
  has_many :facilities, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }
end
