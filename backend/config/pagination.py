"""
Páginas opcionales: con `page` o `page_size` se devuelve solo ese tramo (la respuesta sigue siendo una
lista) y el total va en `X-Total-Count`. Sin parámetros, todo, como antes.
"""
from rest_framework.response import Response

MAX_SIZE = 200


def _number(value, default):
    try:
        return max(1, int(value))
    except (TypeError, ValueError):
        return default


def listing(request, qs, serializer, newest_by=None):
    """Respuesta de un listado. Con `newest_by`, la primera página es la de lo más reciente."""
    params = request.query_params
    if 'page' not in params and 'page_size' not in params:
        return Response(serializer(qs, many=True).data)
    size = min(_number(params.get('page_size'), 20), MAX_SIZE)
    start = (_number(params.get('page'), 1) - 1) * size
    total = qs.count()
    if newest_by:
        items = list(qs.order_by(f'-{newest_by}')[start:start + size])[::-1]
    else:
        if not qs.ordered:
            qs = qs.order_by('pk')
        items = qs[start:start + size]
    response = Response(serializer(items, many=True).data)
    response['X-Total-Count'] = str(total)
    return response
