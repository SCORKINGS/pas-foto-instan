class AppError extends Error {
  constructor(status, message, details) {
    super(message);
    this.status = status;
    this.details = details;
  }
}
module.exports = {
  AppError,
  badRequest: (m, d) => new AppError(400, m, d),
  notFound: (m) => new AppError(404, m),
  tooLarge: (m) => new AppError(413, m),
  unprocessable: (m, d) => new AppError(422, m, d),
};
