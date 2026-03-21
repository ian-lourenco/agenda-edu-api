class ApplicationService
  def self.call(...)
    new(...).call
  end

  class Result
    attr_reader :data, :message

    def initialize(success:, data: nil, message: '')
      @success = success
      @data = data
      @message = message
    end

    def success?
      @success
    end

    alias successful? success?

    def failure?
      !success?
    end

    private

    attr_reader :success
  end
  private_constant :Result

  class SuccessResult < Result
    def initialize(data: nil, message: '')
      super(success: true, data:, message:)
    end
  end

  class FailureResult < Result
    def initialize(data: nil, message: '')
      super(success: false, data:, message:)
    end
  end
end
