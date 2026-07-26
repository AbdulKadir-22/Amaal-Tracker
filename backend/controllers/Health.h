#pragma once

#include <drogon/HttpController.h>
using namespace drogon;

class Health : public HttpController<Health>
{
  public: 
    METHOD_LIST_BEGIN
    ADD_METHOD_TO(Health::health, "/health", Get);
    METHOD_LIST_END

    void health(
      const HttpRequestPtr &req,
      std::function<void(const HttpResponsePtr &)> &&callback
    );
};