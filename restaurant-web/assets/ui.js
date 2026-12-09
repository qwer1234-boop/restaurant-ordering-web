/* 餐厅 Web 前端 · 公共 UI 工具 */
(function () {
    // HTML 转义，防止内容破坏页面结构
  function esc(value) {
    return String(value == null ? '' : value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

    // 金额格式化为两位小数
  function money(value) {
    const n = Number(value || 0);
    return '¥' + n.toFixed(2);
  }

    // 把订单状态映射成 CSS 类
  function statusClass(status) {
    if (!status) return '';
    if (status.indexOf('待处理') > -1) return 'pending';
    if (status.indexOf('制作中') > -1) return 'cooking';
    if (status.indexOf('已完成') > -1) return 'done';
    if (status.indexOf('已取消') > -1) return 'cancel';
    return '';
  }

    // 返回状态的下一步动作和是否可取消（保留兼容）
  function statusMeta(status) {
    return {
      '待处理': { action: '接单', next: '制作中', canCancel: true },
      '制作中': { action: '出餐', next: '已完成', canCancel: true },
      '已完成': { action: '', next: '', canCancel: false },
      '已取消': { action: '', next: '', canCancel: false }
    }[status] || { action: '', next: '', canCancel: false };
  }

    // 没有 token 时跳转登录页
  function requireOwner() {
    if (!window.Session || !window.Session.token()) {
      location.href = 'login.html';
      return false;
    }
    return true;
  }

    // 显示短提示，2.2 秒后自动消失
  function toast(message, isError) {
    const el = document.createElement('div');
    el.className = 'toast' + (isError ? ' error' : '');
    el.textContent = message;
    document.body.appendChild(el);
    setTimeout(() => el.remove(), 2200);
  }

    // 渲染菜品图片；加载失败显示通用占位
  function dishCover(dish) {
    return '<div class="dish-cover">' +
      '<img src="' + window.dishImage(dish.name) + '" alt="' + esc(dish.name) + '" ' +
      'onerror="this.style.display=\'none\';this.nextElementSibling.style.display=\'flex\'">' +
      '<span class="fallback" style="display:none">🍽️</span>' +
      '</div>';
  }

  window.UI = { esc, money, statusClass, statusMeta, requireOwner, toast, dishCover };
})();
