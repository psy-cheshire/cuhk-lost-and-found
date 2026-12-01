class Facility < ApplicationRecord
  belongs_to :zone
  has_many :users, dependent: :restrict_with_error
  has_many :items, dependent: :restrict_with_error
  has_many :claims, through: :items

  before_validation :assign_slug

  validates :name, :slug, presence: true
  validates :name, :slug, uniqueness: { case_sensitive: false }

  private

  def assign_slug
    self.slug = name.to_s.parameterize if slug.blank?
  end
end
