# Pushover GitHub Action

Send push notifications to your devices via [Pushover](https://pushover.net/) from your GitHub Actions workflows.

## Prerequisites

You'll need:
- A Pushover account
- Your Pushover **User Key** (found on your [Pushover dashboard](https://pushover.net/))
- A Pushover **API Token** (create an application/API token on your [Pushover dashboard](https://pushover.net/apps/build))

## Setup

Add your Pushover credentials as secrets in your GitHub repository:

1. Go to your repository's **Settings** > **Secrets and variables** > **Actions**
2. Add the following secrets:
   - `PUSHOVER_TOKEN`: Your Pushover API token
   - `PUSHOVER_USER`: Your Pushover user key

## Usage

### Basic Example

```yaml
- name: Send Pushover notification
  uses: denibertovic/pushover-action@v1
  with:
    token: ${{ secrets.PUSHOVER_TOKEN }}
    user: ${{ secrets.PUSHOVER_USER }}
    message: "Deployment completed successfully!"
```

### Advanced Example

```yaml
- name: Send detailed notification
  uses: denibertovic/pushover-action@v1
  with:
    token: ${{ secrets.PUSHOVER_TOKEN }}
    user: ${{ secrets.PUSHOVER_USER }}
    message: "Build #${{ github.run_number }} completed"
    title: "CI/CD Pipeline"
    url: "https://github.com/${{ github.repository }}/actions/runs/${{ github.run_id }}"
    priority: "1"
```

### Complete Workflow Example

```yaml
name: Deploy and Notify

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Deploy application
        run: |
          # Your deployment steps here
          echo "Deploying..."

      - name: Notify success
        if: success()
        uses: denibertovic/pushover-action@v1
        with:
          token: ${{ secrets.PUSHOVER_TOKEN }}
          user: ${{ secrets.PUSHOVER_USER }}
          message: "Deployment to production completed successfully!"
          title: "Deployment Success"
          priority: "0"

      - name: Notify failure
        if: failure()
        uses: denibertovic/pushover-action@v1
        with:
          token: ${{ secrets.PUSHOVER_TOKEN }}
          user: ${{ secrets.PUSHOVER_USER }}
          message: "Deployment failed! Check the logs."
          title: "Deployment Failed"
          priority: "1"
          url: "https://github.com/${{ github.repository }}/actions/runs/${{ github.run_id }}"
```

### Reusable Workflow Example

You can create a reusable workflow to standardize notifications across multiple repositories.

**Step 1:** Create a reusable workflow file `.github/workflows/notify-pushover.yml`:

```yaml
name: Pushover Notification

on:
  workflow_call:
    inputs:
      message:
        description: "Notification message"
        required: true
        type: string
      title:
        description: "Notification title"
        required: false
        type: string
      priority:
        description: "Message priority (-2 to 2)"
        required: false
        type: string
        default: "0"
      url:
        description: "Supplementary URL"
        required: false
        type: string
    secrets:
      PUSHOVER_TOKEN:
        required: true
      PUSHOVER_USER:
        required: true

jobs:
  notify:
    runs-on: ubuntu-latest
    steps:
      - name: Send notification
        uses: denibertovic/pushover-action@v1
        with:
          token: ${{ secrets.PUSHOVER_TOKEN }}
          user: ${{ secrets.PUSHOVER_USER }}
          message: ${{ inputs.message }}
          title: ${{ inputs.title }}
          priority: ${{ inputs.priority }}
          url: ${{ inputs.url }}
```

**Step 2:** Call the reusable workflow from another workflow:

```yaml
name: Deploy

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Deploy
        run: echo "Deploying..."

  notify-success:
    needs: deploy
    if: success()
    uses: ./.github/workflows/notify-pushover.yml
    with:
      message: "Deployment completed successfully!"
      title: "Deployment Success"
      priority: "0"
    secrets:
      PUSHOVER_TOKEN: ${{ secrets.PUSHOVER_TOKEN }}
      PUSHOVER_USER: ${{ secrets.PUSHOVER_USER }}

  notify-failure:
    needs: deploy
    if: failure()
    uses: ./.github/workflows/notify-pushover.yml
    with:
      message: "Deployment failed! Check the logs."
      title: "Deployment Failed"
      priority: "1"
      url: "https://github.com/${{ github.repository }}/actions/runs/${{ github.run_id }}"
    secrets:
      PUSHOVER_TOKEN: ${{ secrets.PUSHOVER_TOKEN }}
      PUSHOVER_USER: ${{ secrets.PUSHOVER_USER }}
```

## Inputs

| Input | Required | Description |
|-------|----------|-------------|
| `token` | Yes | Your Pushover API token |
| `user` | Yes | Your Pushover user key or group key |
| `message` | Yes | The message content to send |
| `title` | No | Message title |
| `url` | No | Supplementary URL to show with the message |
| `priority` | No | Message priority: `-2` (lowest) to `2` (emergency). Default: `0` |
| `device` | No | Specific device name to send the notification to |

## Priority Levels

- `-2`: No notification/alert
- `-1`: Quiet notification
- `0`: Normal priority (default)
- `1`: High priority
- `2`: Emergency priority (requires acknowledgment)

## License

MIT

## Resources

- [Pushover API Documentation](https://pushover.net/api)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
