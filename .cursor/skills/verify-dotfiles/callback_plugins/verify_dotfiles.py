# Print playbook task results for verification.
# Skip lines include the condition that skipped the task.
# Result dictionaries, facts, and the process environment are not printed.

from __future__ import absolute_import, division, print_function

__metaclass__ = type

DOCUMENTATION = r'''
    name: verify_dotfiles
    type: stdout
    short_description: Task results for dotfiles verification
    description:
        - Default Ansible playbook output that records why a task was skipped.
        - Does not dump task results, gathered facts, or the environment.
    extends_documentation_fragment:
      - default_callback
'''

from ansible import constants as C
from ansible.plugins.callback.default import CallbackModule as DefaultCallback


class CallbackModule(DefaultCallback):
    CALLBACK_VERSION = 2.0
    CALLBACK_TYPE = 'stdout'
    CALLBACK_NAME = 'verify_dotfiles'

    def v2_runner_on_ok(self, result):
        action = result._task.action or ''
        changed = bool(result._result.get('changed', False))
        parts = []
        if changed and action in (
            'file', 'ansible.builtin.file',
            'template', 'ansible.builtin.template',
            'git', 'ansible.builtin.git',
        ):
            for key in ('dest', 'src', 'path'):
                value = result._result.get(key)
                if isinstance(value, str):
                    parts.append('%s=%s' % (key, value))
        super(CallbackModule, self).v2_runner_on_ok(result)
        if parts:
            self._display.display('paths: ' + ' '.join(parts))

    def v2_runner_on_skipped(self, result):
        if not self.get_option('display_skipped_hosts'):
            return

        reason = result._result.get('false_condition')
        skip_reason = result._result.get('skip_reason')
        host = result._host.get_name()

        if self._last_task_banner != result._task._uuid:
            self._print_task_banner(result._task)

        if result._task.loop is not None and 'results' in result._result:
            for item in result._result.get('results') or []:
                item_reason = item.get('false_condition') or item.get('skip_reason') or ''
                self._display.display(
                    "skipping: [%s] item=%s false_condition=%s" % (host, item.get('item', ''), item_reason),
                    color=C.COLOR_SKIP,
                )
            return

        msg = "skipping: [%s]" % host
        if reason:
            msg += " false_condition=%s" % reason
        elif skip_reason:
            msg += " skip_reason=%s" % skip_reason
        self._display.display(msg, color=C.COLOR_SKIP)
