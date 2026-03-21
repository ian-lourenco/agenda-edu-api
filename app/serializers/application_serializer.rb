class ApplicationSerializer
  def initialize(object)
    @object = object
  end

  def as_json
    raise NotImplementedError, "#{self.class}#as_json not implemented"
  end

  private

  attr_reader :object
end
