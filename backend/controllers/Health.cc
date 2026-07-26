#include "Health.h"

void Health::health(
    const HttpRequestPtr &req,
    std::function<void(const HttpResponsePtr &)> &&callback
)
{
    Json::Value json;
    json["status"] = "okay, Backend is working you can write the get route now";

    auto resp = HttpResponse::newHttpJsonResponse(json);
    callback(resp);
}